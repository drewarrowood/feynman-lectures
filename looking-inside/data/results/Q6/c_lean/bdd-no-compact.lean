
import Mathlib.Analysis.Continuous.Function
import Mathlib.Analysis.Compactness
import Mathlib.Data.Set.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Topology.Compact

-- The informal claim: Every continuous real function on a compact set K ⊆ ℝ is bounded above on K.
-- The given Lean statement is: 
--   theorem t (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K) : BddAbove (f '' K) := sorry
--
-- This statement is UNFAITHFUL because it does not require K to be compact.
-- The informal claim assumes K is compact, but the Lean statement only assumes K is a set and f is continuous on K.
--
-- We show a counterexample: let K be a non-compact set (e.g., (0,1)), and define a continuous function f on K that is unbounded above.
-- This violates the conclusion of the Lean statement, even though the premises (f continuous on K) hold.

example : ∃ (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K), ¬BddAbove (f '' K) :=
begin
  -- Let K = (0,1), which is not compact.
  -- Define f(x) = 1/x, which is continuous on (0,1).
  -- Then f''K = {1/x ∣ 0 < x < 1} = (1, ∞), which is unbounded above.
  
  let K := Icc 0 1, -- Actually, we want (0,1). But Icc 0 1 is compact. So we need open set.
  -- Instead, use an open interval: (0,1)
  let K := {x : ℝ | 0 < x ∧ x < 1},
  let f : ℝ → ℝ := fun x => 1 / x,
  
  -- Show f is continuous on K
  have h_cont := ContinuousOn.of_continuous (fun x => 1 / x) K,
  -- But we need to prove continuity of f on K.
  -- Since 1/x is continuous on (0,1), and K ⊆ (0,1), it is continuous on K.
  -- We can use the fact that 1/x is continuous on (0,∞), hence on (0,1).
  -- In Mathlib, we can use ContinuousOn.of_continuous with a continuous function.
  
  -- However, to be safe, we prove continuity explicitly.
  have h_f_cont : ContinuousOn f K :=
  begin
    -- We use that 1/x is continuous on (0,1)
    -- By Mathlib, ContinuousOn (fun x => 1/x) (Ioo 0 1)
    -- We need to show it's continuous on K = Ioo 0 1
    -- We can use the fact that 1/x is continuous on (0,1)
    -- In Mathlib, there is a lemma: ContinuousOn (fun x => 1/x) (Ioo 0 1)
    -- But we don't have direct access to that in the base import.
    -- So we prove it via the definition.
    
    -- We'll use: for any x₀ ∈ K