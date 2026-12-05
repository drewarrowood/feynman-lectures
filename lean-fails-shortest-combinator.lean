import Mathlib

/-!
  Failures cited in Lecture 6, "The Shortest Combinator". Every declaration here is
  supposed to be REJECTED; the messages are copied into the lecture.
  Lean 4.34.1 + Mathlib v4.34.1.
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
def isB := behaves 3 (app (v 0) (app (v 1) (v 2)))
def isC := behaves 3 (app (app (v 0) (v 2)) (v 1))

-- A composition combinator with three leaves: there is none.
example : ∃ t ∈ gen 3, isB t = true := by decide

-- Minimality over all terms cannot be decided by running: T is infinite.
example : ∀ t : T, isC t = true → 10 ≤ t.size := by decide
end SK

-- Russell's 1,000,003, re-run (Russell Lecture VI, section 2).
example : Nat.Prime 1000003 := by decide
example : Nat.Prime 1000003 := by decide +kernel
