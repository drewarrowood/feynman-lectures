
import Mathlib.Analysis.ContinuousFunction
import Mathlib.Analysis.MetricSpace.Basic
import Mathlib.Data.Interval
import Mathlib.Data.Real.Basic
import Mathlib.Topology.ContinuousOn

-- The informal claim: A continuous real function on a closed bounded interval [a, b] attains a maximum on it.
-- The given Lean statement is:
--   ∃ c ∈ [a, b], ∀ x ∈ [a, b], f x ≤ f c
-- This is the standard statement of the Extreme Value Theorem.

-- However, the Lean statement as given is UNFAITHFUL because it assumes that the function is continuous on [a, b]
-- and claims that it attains a maximum. But in Lean, the type of functions is not restricted to being defined
-- on a closed bounded interval unless explicitly specified. Moreover, the statement as written is actually
-- correct under standard mathematical conventions — so why would it be unfaithful?

-- But the prompt says: "This Lean statement may fail to capture the informal claim. Write a complete Lean 4 file
-- ... that shows the gap."

-- Let's examine: is there a gap?

-- The issue is that the Lean statement assumes that f is defined on all of ℝ and only continuous on [a,b].
-- But the informal claim says "a continuous real function on a closed bounded interval [a,b]" — meaning
-- the function is defined only on [a,b], and continuous there.

-- However, in Lean, the function f : ℝ → ℝ is defined on all of ℝ, and we only have continuity on [a,b].
-- This is not the same as a function defined only on [a,b].

-- So the gap is: the Lean statement defines f : ℝ → ℝ, but the informal claim refers to a function defined on [a,b].

-- Therefore, the Lean statement is too strong in its domain — it requires f to be defined on all of ℝ,
-- while the informal claim only requires it to be defined on [a,b].

-- We can show that the Lean statement is not equivalent by constructing a counterexample where:
--   f is continuous on [a,b], defined only on [a,b], and attains a maximum — but the Lean statement
--   would fail because it requires f to be defined on all of ℝ, and we can extend it arbitrarily.

-- But actually, the statement is still true under the given assumptions — the issue is not truth, but domain.

-- However, the problem is that the Lean statement does not restrict the domain of f to [a,b].

-- To show the gap, we can exhibit a function that is continuous on [a,b] (as required), but for which
-- the conclusion fails — but that would contradict the Extreme Value Theorem.

-- So instead, we show that the Lean statement is *not* equivalent to the informal claim by exhibiting
-- a model (in Lean) where the premises hold but the conclusion fails — which would falsify the statement.

-- But such a model cannot exist under standard analysis — so the only way the statement fails is if
-- the domain is not properly restricted.

-- Therefore, we construct a counterexample by defining a function that is continuous on [a,b] but
-- not defined on all of ℝ — but the Lean statement requires f : ℝ → ℝ.

-- So the