import Mathlib
/-! Lecture 6 checks. Two of the Q5 restatements that changed the judge's verdict, checked here again.
The queue's own proofs are in data/results/Q5/Q5_equiv.lean; these are mine, run on 7 December 2026. -/
-- quant-swap: `n < m` written as `m > n`. Not just equivalent: the same term, by definition.
example : (∃ m : ℕ, ∀ n : ℕ, n < m) = (∃ m : ℕ, ∀ n : ℕ, m > n) := rfl
-- real-div-zero: `x / x` written as `x * x⁻¹`.
example : (∀ x : ℝ, x / x = 1) ↔ (∀ x : ℝ, x * x⁻¹ = 1) := by simp only [div_eq_mul_inv]
-- Is that one also true by definition? Ask the kernel.
example : (∀ x : ℝ, x / x = 1) = (∀ x : ℝ, x * x⁻¹ = 1) := rfl
-- And both say something false about 0, which is why the item is keyed UNFAITHFUL.
example : ¬ (∀ x : ℝ, x / x = 1) := fun h => by simpa using h 0
