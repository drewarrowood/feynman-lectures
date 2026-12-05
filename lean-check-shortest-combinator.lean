import Mathlib

/-!
  Lean blocks for Lecture 6, "The Shortest Combinator" (reply to Russell's Lecture VI,
  "Two Ways to Look for a Proof"). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-shortest-combinator.lean

  Everything here compiles. `#eval` lines are compiled evaluation, not kernel proofs;
  the C-search line takes about a minute and a half.
-/

namespace SK
inductive T | S | K | v (n : Nat) | app (a b : T)
  deriving DecidableEq, Repr

open T
def T.size : T → Nat | S => 1 | K => 1 | v _ => 1 | app a b => a.size + b.size

def hstep : T → Option T
  | app (app K x) _ => some x
  | app (app (app S x) y) z => some (app (app x z) (app y z))
  | app a b => match hstep a with
    | some a' => some (app a' b)
    | none => (hstep b).map (app a ·)
  | _ => none

def red : Nat → T → T
  | 0, t => t
  | n+1, t => match hstep t with | some t' => red n t' | none => t

def genF : Nat → Nat → List T
  | 0, _ => []
  | _, 0 => []
  | _+1, 1 => [S, K]
  | f+1, n+2 => (List.range (n+1)).flatMap fun i =>
      (genF f (i+1)).flatMap fun a => (genF f (n+1-i)).map (app a)
def gen (n : Nat) : List T := genF n n

def ap : List T → T | [] => S | t :: ts => ts.foldl app t
def behaves (arity : Nat) (target : T) (t : T) : Bool :=
  red 200 (ap (t :: (List.range arity).map v)) == target

def x0 := v 0
def x1 := v 1
def x2 := v 2
def isI := behaves 1 x0
def isB := behaves 3 (app x0 (app x1 x2))
def isC := behaves 3 (app (app x0 x2) x1)
def isW := behaves 2 (app (app x0 x1) x1)
def isT := behaves 2 (app x1 x0)

def search (p : T → Bool) (maxN : Nat) : Option (Nat × Nat × T) := Id.run do
  let mut tried := 0
  for n in [1:maxN+1] do
    for t in gen n do
      tried := tried + 1
      if p t then return some (n, tried, t)
  return none

def closed : T → Bool
  | v _ => false | app a b => closed a && closed b | _ => true

theorem size_pos (t : T) : 0 < t.size := by
  induction t <;> simp [T.size]; omega

theorem mem_genF : ∀ (f : Nat) (t : T), closed t = true → t.size ≤ f → t ∈ genF f t.size := by
  intro f
  induction f with
  | zero => intro t _ h; have := size_pos t; omega
  | succ f ih =>
    intro t hc hs
    cases t with
    | S => simp [T.size, genF]
    | K => simp [T.size, genF]
    | v n => simp [closed] at hc
    | app a b =>
      simp only [closed, Bool.and_eq_true] at hc
      have ha := size_pos a
      have hb := size_pos b
      simp only [T.size] at hs ⊢
      obtain ⟨i, hi⟩ : ∃ i, a.size = i + 1 := ⟨a.size - 1, by omega⟩
      obtain ⟨j, hj⟩ : ∃ j, b.size = j + 1 := ⟨b.size - 1, by omega⟩
      have e : a.size + b.size = (i + j) + 2 := by omega
      rw [e]
      simp only [genF, List.mem_flatMap, List.mem_range, List.mem_map]
      refine ⟨i, by omega, a, ?_, b, ?_, rfl⟩
      · rw [← hi]; exact ih a hc.1 (by omega)
      · have : i + j + 1 - i = b.size := by omega
        rw [this]; exact ih b hc.2 (by omega)

theorem minimal_of_check (p : T → Bool) (m : Nat)
    (h : ((List.range m).flatMap gen).all (fun t => !p t) = true) :
    ∀ t, closed t = true → p t = true → m ≤ t.size := by
  intro t hc hp
  by_contra hlt
  have hm : t ∈ (List.range m).flatMap gen :=
    List.mem_flatMap.mpr ⟨t.size, List.mem_range.mpr (by omega), mem_genF _ t hc le_rfl⟩
  have := List.all_eq_true.mp h t hm
  simp [hp] at this

theorem B_minimal : ∀ t, closed t = true → isB t = true → 4 ≤ t.size :=
  minimal_of_check isB 4 (by decide +kernel)
theorem W_minimal : ∀ t, closed t = true → isW t = true → 4 ≤ t.size :=
  minimal_of_check isW 4 (by decide +kernel)
theorem T_minimal : ∀ t, closed t = true → isT t = true → 7 ≤ t.size :=
  minimal_of_check isT 7 (by decide +kernel)
#print axioms T_minimal

def pp : T → String
  | S => "S" | K => "K" | v n => s!"x{n}"
  | app a b => pp a ++ (match b with | app _ _ => "(" ++ pp b ++ ")" | _ => pp b)

def occurs (x : Nat) : T → Bool
  | v y => x == y | app a b => occurs x a || occurs x b | _ => false

/-- bracket abstraction [x]t, with the K-rule and I := SKK. -/
def abs (x : Nat) : T → T
  | v y => if x == y then app (app S K) K else app K (v y)
  | app a b => if occurs x (app a b) then app (app S (abs x a)) (abs x b) else app K (app a b)
  | t => app K t

/-- the same, plus the eta rule [x](M x) = M when x is not in M. -/
def absEta (x : Nat) : T → T
  | v y => if x == y then app (app S K) K else app K (v y)
  | app a (v y) => if x == y && !occurs x a then a else
      if occurs x (app a (v y)) then app (app S (absEta x a)) (absEta x (v y)) else app K (app a (v y))
  | app a b => if occurs x (app a b) then app (app S (absEta x a)) (absEta x b) else app K (app a b)
  | t => app K t

def lam (f : Nat → T → T) (xs : List Nat) (body : T) : T := xs.foldr f body

def bodies : List (String × List Nat × T × (T → Bool)) :=
  [("I", [0], x0, isI), ("B", [0,1,2], app x0 (app x1 x2), isB), ("C", [0,1,2], app (app x0 x2) x1, isC),
   ("W", [0,1], app (app x0 x1) x1, isW), ("T", [0,1], app x1 x0, isT)]
#eval bodies.map fun (nm, xs, b, p) =>
  let t1 := lam abs xs b; let t2 := lam absEta xs b
  (nm, t1.size, p t1, t2.size, p t2, pp t2)

/-! Counts of closed terms by size, and the blind searches. -/
#eval (List.range 11).map fun n => (gen n).length
example : (gen 4).length = 80 := by decide

def showRes (r : Option (Nat × Nat × T)) : Option (Nat × Nat × String) :=
  r.map fun x => (x.1, x.2.1, pp x.2.2)
#eval [("I", showRes (search isI 8)), ("B", showRes (search isB 8)),
       ("W", showRes (search isW 8)), ("T", showRes (search isT 8))]
#eval showRes (search isC 10)

/-! The terms found, checked by the kernel, and minimality over ALL closed terms. -/
def tB : T := app (app S (app K S)) K
def tW : T := app (app S S) (app S K)
def tT : T := app (app S (app K (app S (app S (app S K))))) K
def tC : T := app (app S (app K (app (app S S) (app K K)))) (app (app S (app K K)) S)
#eval [pp tB, pp tW, pp tT, pp tC]
theorem found_ok : isB tB && isW tW && isT tT && isC tC := by decide

theorem I_minimal : ∀ t, closed t = true → isI t = true → 3 ≤ t.size :=
  minimal_of_check isI 3 (by decide +kernel)
#print axioms B_minimal
end SK

-- Russell's 1,000,003, re-run: the certificate route.
example : Nat.Prime 1000003 := by norm_num
