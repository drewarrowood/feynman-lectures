
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Sum
import Mathlib.Data.Int.Div

-- The informal claim: For every natural number n, the sum of the first n positive integers 1 + 2 + ... + n equals n(n+1)/2.

-- The Lean statement in question uses Finset.range n, which gives elements from 0 to n-1.
-- Therefore, the sum ∑ i ∈ Finset.range n, i is 0 + 1 + 2 + ... + (n-1) = (n-1)*n/2.
-- But the informal claim is about 1 + 2 + ... + n = n(n+1)/2.

-- So the Lean statement is FALSE in general, because it computes the sum from 0 to n-1, not from 1 to n.

-- We show that the Lean statement does NOT hold by providing a counterexample.

-- For n = 1:
-- Left-hand side: ∑ i ∈ Finset.range 1, i = 0
-- Right-hand side: 1 * (1 + 1) / 2 = 2 / 2 = 1
-- 0 ≠ 1 → counterexample.

-- Therefore, the Lean statement is false.

theorem t_fails : ∃ n : ℕ, ∑ i ∈ Finset.range n, i ≠ n * (n + 1) / 2 :=
begin
  -- We show that for n = 1, the sum is 0, but n(n+1)/2 is 1.
  -- We need to be careful: in Lean, division by 2 for natural numbers is integer division?
  -- Actually, in Mathlib, for natural numbers, n * (n + 1) / 2 is defined only when n*(n+1) is even,
  -- and since n and n+1 are consecutive, one is even, so it's always an integer.
  -- But the division is in ℤ, and in Lean, division of natural numbers by 2 is defined as integer division.

  -- In Mathlib, `n * (n + 1) / 2` is well-defined as an integer because n(n+1) is even.
  -- But we are comparing it to a sum of integers.

  -- We compute both sides for n = 1:
  -- Sum: ∑ i ∈ Finset.range 1, i = 0
  -- Value: 1 * (1 + 1) / 2 = 2 / 2 = 1

  -- So 0 ≠ 1.

  -- We prove this using the fact that the sum from 0 to n-1 is (n-1)*n/2.

  -- We will show that for n = 1, the two expressions differ.

  have h1 : ∑ i ∈ Finset.range 1, i = 0 := by rw [Finset.sum_range, Nat.sum_range_succ, Nat.sum_range_zero],
  have h2 : 1 * (1 + 1) / 2 = 1 := by rw [Nat.mul_add, Nat.div_mul, Nat.div_two_eq_div_two, Nat.div_two_eq_div_two, Nat.div_two_eq_div_two],
  -- Actually, we can just compute directly