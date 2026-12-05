import Mathlib

/-!
  Failures cited in Lecture 0. Every declaration in this file is supposed to be
  REJECTED; the messages are copied into the lecture. Lean 4.34.1 + Mathlib v4.34.1.
-/

-- Russell's own lean-fails block: the class R cannot even be written down.
def R : Set (Set ℕ) := {x | x ∉ x}

-- Swapping the quantifiers is not a rule of logic.
example (α : Type) (L : α → α → Prop) (h : ∀ x, ∃ y, L x y) : ∃ y, ∀ x, L x y := by
  exact?

-- The diagonal is not in the range: no f hits it, so this fails.
set_option maxRecDepth 100000 in
example : ∃ f : Fin 2 → Fin 2 → Bool, ∃ i, f i = (fun j => !(f j j)) := by decide

-- With a Membership instance at the bottom level, R is definable, but asking
-- whether R is a member of itself needs an instance one level up.
section
local instance silly : Membership (Set ℕ) (Set ℕ) := ⟨fun s t => s = t⟩
def R' : Set (Set ℕ) := {x | x ∉ x}
example : R' ∈ R' := sorry
end
