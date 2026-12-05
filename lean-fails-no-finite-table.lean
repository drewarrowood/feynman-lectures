import Mathlib

/-!
  Failures cited in Lecture 2, "No Finite Table". Every declaration here is supposed
  to be REJECTED; the messages are copied into the lecture. Lean 4.34.1 + Mathlib v4.34.1.
-/

-- A proof of p ∨ q does not tell you which side: no Bool can be computed from it.
def whichSide {p q : Prop} (h : p ∨ q) : Bool :=
  match h with
  | Or.inl _ => true
  | Or.inr _ => false

-- Classical decidability exists, but there is nothing to run.
def classicalAnswer (p : Prop) : Bool := @decide p (Classical.propDecidable p)

-- `decide` needs a procedure; an arbitrary proposition has none.
example (p : Prop) : p ∨ ¬p := by decide

-- Closing the statement over p does not help: now there is no instance to find.
example : ∀ p : Prop, p ∨ ¬p := by decide
