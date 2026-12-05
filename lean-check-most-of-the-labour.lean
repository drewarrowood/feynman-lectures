import Mathlib

/-!
  Lean blocks for Lecture 3, "Most of the Labour" (reply to Russell's Lecture III,
  "The Logic Inside the Logic"). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-most-of-the-labour.lean

  Everything here compiles. A small first-order language (a constant, a unary function,
  one binary relation, equality), de Bruijn indices as in Russell's lecture.
-/

namespace Labour

inductive Term where
  | var  : ℕ → Term
  | zero : Term
  | succ : Term → Term
  deriving DecidableEq, Repr

inductive Formula where
  | falsum : Formula
  | eq     : Term → Term → Formula
  | rel    : Term → Term → Formula
  | imp    : Formula → Formula → Formula
  | all    : Formula → Formula
  deriving DecidableEq, Repr

structure Model where
  D : Type
  z : D
  s : D → D
  r : D → D → Prop

def cons {D : Type} (a : D) (v : ℕ → D) : ℕ → D
  | 0     => a
  | i + 1 => v i

def Term.eval (M : Model) (v : ℕ → M.D) : Term → M.D
  | .var i  => v i
  | .zero   => M.z
  | .succ t => M.s (t.eval M v)

def Formula.sat (M : Model) : (ℕ → M.D) → Formula → Prop
  | _, .falsum  => False
  | v, .eq s t  => s.eval M v = t.eval M v
  | v, .rel s t => M.r (s.eval M v) (t.eval M v)
  | v, .imp φ ψ => φ.sat M v → ψ.sat M v
  | v, .all φ   => ∀ a : M.D, φ.sat M (cons a v)

/-! ### Substitution: a simultaneous substitution σ, lifted under binders. -/

def Term.subst (σ : ℕ → Term) : Term → Term
  | .var i  => σ i
  | .zero   => .zero
  | .succ t => .succ (t.subst σ)

def Term.shift : Term → Term := Term.subst (fun i => .var (i + 1))

/-- under a binder: index 0 stays bound, every other index is σ's, shifted past the binder -/
def up (σ : ℕ → Term) : ℕ → Term
  | 0     => .var 0
  | i + 1 => (σ i).shift

def Formula.subst : (ℕ → Term) → Formula → Formula
  | _, .falsum  => .falsum
  | σ, .eq s t  => .eq (s.subst σ) (t.subst σ)
  | σ, .rel s t => .rel (s.subst σ) (t.subst σ)
  | σ, .imp φ ψ => .imp (φ.subst σ) (ψ.subst σ)
  | σ, .all φ   => .all (φ.subst (up σ))

/-- instantiate the outermost bound variable with t -/
def Formula.inst (φ : Formula) (t : Term) : Formula := φ.subst (cons t .var)

/-! ### The dull lemmas. -/

lemma Term.eval_subst (M : Model) (v : ℕ → M.D) (σ : ℕ → Term) (t : Term) :
    (t.subst σ).eval M v = t.eval M (fun i => (σ i).eval M v) := by
  induction t with
  | var i => rfl
  | zero => rfl
  | succ t ih => simp [Term.subst, Term.eval, ih]

lemma Term.eval_shift (M : Model) (v : ℕ → M.D) (a : M.D) (t : Term) :
    t.shift.eval M (cons a v) = t.eval M v := by
  simp [Term.shift, Term.eval_subst, Term.eval, cons]

lemma eval_up (M : Model) (v : ℕ → M.D) (σ : ℕ → Term) (a : M.D) :
    (fun i => (up σ i).eval M (cons a v)) = cons a (fun i => (σ i).eval M v) := by
  funext i; cases i with
  | zero => rfl
  | succ i => simp [up, cons, Term.eval_shift]

theorem Formula.sat_subst (M : Model) (φ : Formula) :
    ∀ (σ : ℕ → Term) (v : ℕ → M.D),
      (φ.subst σ).sat M v ↔ φ.sat M (fun i => (σ i).eval M v) := by
  induction φ with
  | falsum => intro σ v; rfl
  | eq s t => intro σ v; simp [Formula.subst, Formula.sat, Term.eval_subst]
  | rel s t => intro σ v; simp [Formula.subst, Formula.sat, Term.eval_subst]
  | imp φ ψ ihφ ihψ => intro σ v; simp [Formula.subst, Formula.sat, ihφ, ihψ]
  | all φ ih =>
    intro σ v
    simp only [Formula.subst, Formula.sat]
    exact forall_congr' fun a => by rw [ih, eval_up]

-- soundness of ∀-elimination, from the substitution lemma
theorem allE_sound (M : Model) (v : ℕ → M.D) (φ : Formula) (t : Term)
    (h : (Formula.all φ).sat M v) : (φ.inst t).sat M v := by
  rw [Formula.inst, Formula.sat_subst]
  have e : (fun i => (cons t Term.var i).eval M v) = cons (t.eval M v) v := by
    funext i; cases i <;> rfl
  rw [e]; exact h _

#print axioms Formula.sat_subst
#print axioms allE_sound

/-! ### The bug the lemma is there to catch: lift under the binder but forget to shift. -/

def upBad (σ : ℕ → Term) : ℕ → Term
  | 0     => .var 0
  | i + 1 => σ i            -- missing `.shift`

def Formula.substBad : (ℕ → Term) → Formula → Formula
  | _, .falsum  => .falsum
  | σ, .eq s t  => .eq (s.subst σ) (t.subst σ)
  | σ, .rel s t => .rel (s.subst σ) (t.subst σ)
  | σ, .imp φ ψ => .imp (φ.substBad σ) (ψ.substBad σ)
  | σ, .all φ   => .all (φ.substBad (upBad σ))

-- ∀z. R z x, with x the free variable 0 (index 1 under the binder); substitute y (free 0) for x.
def phi : Formula := .all (.rel (.var 0) (.var 1))
def toY : ℕ → Term := fun _ => .var 0

#eval phi.subst toY      -- ∀z. R z y : index 1 under the binder
#eval phi.substBad toY   -- ∀z. R z z : captured

-- a two-element model: R is ≤ on Fin 2; y is assigned 0
def two : Model := { D := Fin 2, z := 0, s := fun _ => 1, r := (· ≤ ·) }
def v0 : ℕ → Fin 2 := fun _ => 0

theorem good_agrees : (phi.subst toY).sat two v0 ↔ phi.sat two (fun i => (toY i).eval two v0) :=
  Formula.sat_subst two phi toY v0

theorem bad_disagrees :
    ¬ ((phi.substBad toY).sat two v0 ↔ phi.sat two (fun i => (toY i).eval two v0)) := by
  simp only [phi, toY, Formula.substBad, upBad, Formula.sat, Term.subst, Term.eval, cons, two, v0]
  decide

/-! ### Proofs as data: a derivation tree and a checker. -/

inductive Tree where
  | hyp  : ℕ → Tree                 -- the i-th hypothesis
  | impI : Formula → Tree → Tree    -- discharge a hypothesis
  | impE : Tree → Tree → Tree
  | allE : Tree → Term → Tree
  | refl : Term → Tree
  deriving Repr

/-- returns the conclusion if the tree is a correct derivation from Γ -/
def check : List Formula → Tree → Option Formula
  | Γ, .hyp i    => Γ[i]?
  | Γ, .impI φ d => (check (φ :: Γ) d).map (.imp φ)
  | Γ, .impE d e =>
    match check Γ d, check Γ e with
    | some (.imp φ ψ), some φ' => if φ = φ' then some ψ else none
    | _, _ => none
  | Γ, .allE d t =>
    match check Γ d with
    | some (.all φ) => some (φ.inst t)
    | _ => none
  | _, .refl t => some (.eq t t)

def Tree.size : Tree → ℕ
  | .hyp _ => 1
  | .impI _ d => d.size + 1
  | .impE d e => d.size + e.size + 1
  | .allE d _ => d.size + 1
  | .refl _ => 1

theorem check_sound (M : Model) :
    ∀ (d : Tree) (Γ : List Formula) (φ : Formula) (v : ℕ → M.D),
      check Γ d = some φ → (∀ ψ ∈ Γ, ψ.sat M v) → φ.sat M v := by
  intro d
  induction d with
  | hyp i =>
    intro Γ φ v h hΓ
    exact hΓ φ (List.mem_of_getElem? h)
  | impI ψ d ih =>
    intro Γ φ v h hΓ
    simp only [check, Option.map_eq_some_iff] at h
    obtain ⟨χ, hχ, rfl⟩ := h
    intro hψ
    exact ih (ψ :: Γ) χ v hχ (by
      intro θ hθ
      rcases List.mem_cons.1 hθ with rfl | hθ
      · exact hψ
      · exact hΓ θ hθ)
  | impE d e ihd ihe =>
    intro Γ φ v h hΓ
    simp only [check] at h
    split at h
    · rename_i φ₁ ψ₁ φ' hd he
      split_ifs at h with heq
      cases h; subst heq
      exact ihd Γ _ v hd hΓ (ihe Γ _ v he hΓ)
    · cases h
  | allE d t ih =>
    intro Γ φ v h hΓ
    simp only [check] at h
    split at h
    · rename_i φ₁ hd
      cases h
      exact allE_sound M v φ₁ t (ih Γ _ v hd hΓ)
    · cases h
  | refl t =>
    intro Γ φ v h _
    simp only [check, Option.some.injEq] at h
    subst h; rfl

#print axioms check_sound

-- ∀x. R x (succ x)  ⊢  R 0 (succ 0), and  ⊢ (∀x. R x (succ x)) → R (succ 0) (succ (succ 0))
def step : Formula := .all (.rel (.var 0) (.succ (.var 0)))
def d1 : Tree := .allE (.hyp 0) .zero
def d2 : Tree := .impI step (.allE (.hyp 0) (.succ .zero))

#eval check [step] d1
#eval check [] d2
#eval (d1.size, d2.size)

theorem d2_checks : check [] d2 = some (.imp step (.rel (.succ .zero) (.succ (.succ .zero)))) := by
  decide

-- provability established by running the checker, then read in one model: ℕ with <
example : ∀ v : ℕ → ℕ, (Formula.imp step (.rel (.succ .zero) (.succ (.succ .zero)))).sat
    ⟨ℕ, 0, Nat.succ, (· < ·)⟩ v :=
  fun v => check_sound _ d2 [] _ v d2_checks (by simp)

#print axioms d2_checks

end Labour

/-! ### Mathlib's typed bound variables, and a numeral that wraps.
  With one bound variable in scope, the bound-variable index has type `Fin 1`.
  A numeral of type `Fin 1` is reduced mod 1, so `&1` is accepted and *is* `&0`. -/

section
open FirstOrder FirstOrder.Language
example : (1 : Fin 1) = 0 := rfl
#check (&1 : Language.empty.Term (Empty ⊕ Fin 1))
example : (&1 : Language.empty.Term (Empty ⊕ Fin 1)) = &0 := rfl
end
