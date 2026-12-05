import Mathlib
-- a coulomb-style force 1/r^2 evaluated at r = 0, with Mathlib's conventions
example : (1 : ℝ) / (0 : ℝ) ^ 2 = 0 := by simp
#eval ((2 : ℚ) / 3, (2 / 3 : ℕ), (3 - 5 : ℕ), (3 - 5 : ℤ))
#print axioms Nat.exists_infinite_primes
-- Bool vs Prop, one more ledger line
theorem bool_em' (b : Bool) : b = true ∨ b = false := by cases b <;> simp
#print axioms bool_em'
