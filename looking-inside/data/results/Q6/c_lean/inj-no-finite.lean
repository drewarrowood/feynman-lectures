
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Function
import Mathlib.Data.Set.Basic
import Mathlib.Data.Function.Injective
import Mathlib.Data.Function.Surjective

-- We show that the Lean statement is UNFAITHFUL by providing a counterexample
-- where f is injective from a finite set to itself, but not surjective.

-- The informal claim: Every injective function from a finite set to itself is surjective.
-- This is true in standard set theory for finite sets, but the Lean statement
-- does not specify that the domain and codomain are finite.

-- The problem: The Lean statement does not assume that the domain is finite.
-- So we can construct a counterexample in an infinite set.

-- However, note: in the context of finite sets, the claim is true.
-- But the Lean statement does not state that the set is finite.

-- Therefore, to show the Lean statement is UNFAITHFUL, we must show that
-- there exists a function f : α → α that is injective but not surjective,
-- where α is a finite set.

-- But wait: in a finite set, injective implies surjective.
-- So if α is finite, then the statement holds.

-- The issue is that the Lean statement does not assume finiteness.

-- So to falsify the statement, we need a model where α is infinite,
-- and f is injective but not surjective.

-- We construct such a model using the natural numbers.

-- Define a function f : ℕ → ℕ that is injective but not surjective.
-- Example: f(n) = n + 1.

-- This function is injective: if f(a) = f(b), then a+1 = b+1 → a = b.
-- It is not surjective: 0 is not in the image.

-- So in the infinite set ℕ, we have an injective function that is not surjective.

-- Therefore, the Lean statement as written is false in general.

-- We prove the negation of the Lean statement for the natural numbers.

theorem counterexample_infinite_set :
  ∃ (α : Type) (f : α → α) (hf : Function.Injective f),
    ¬ Function.Surjective f :=
begin
  -- Take α = ℕ, f(n) = n + 1
  let α := ℕ,
  let f : α → α := fun n => n + 1,
  
  -- Show f is injective
  have h_inj : Function.Injective f :=
    begin
      rintro a b (h : f a = f b),
      rw [f, f],
      have h1 : a + 1 = b + 1 := h,
      rw [add_eq_add] at h1,
      exact h1,
    end,
  
  -- Show f is not surjective
  have h_not_surj : ¬ Function.Surjective f :=
    begin
      -- Assume for contradiction that f is surjective
      -- Then for every n : ℕ, there exists m such that f(m) = n
      -- i.e., m + 1 = n → m = n - 1
      -- So n = 0 would require m = -1, which is not in ℕ
      -- So 0 is not in the