import Mathlib

/-!
  Failures cited in Lecture 9, "The Inventory". Every declaration here is
  supposed to be REJECTED; the messages are copied into the lecture.
  Lean 4.34.1 + Mathlib v4.34.1.
-/

namespace Inventory
-- `itauto`, documented as complete for intuitionistic propositional logic, on the hard direction.
theorem dm_intuit (p q : Prop) : ¬ (p ∧ q) → ¬ p ∨ ¬ q := by itauto
-- ... and on weak excluded middle.
theorem wem_intuit (p : Prop) : ¬ p ∨ ¬ ¬ p := by itauto

-- A bounded decidable step, but stated over an arbitrary predicate: `decide` cannot run it.
theorem bounded (P : ℕ → Prop) [DecidablePred P] (h : ¬ ∀ n < 10, ¬ P n) : ∃ n < 10, P n := by
  decide
end Inventory
