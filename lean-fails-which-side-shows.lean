import Mathlib

/-!
  Failures cited in Lecture 7, "Which Side Shows". Every declaration here is
  supposed to be REJECTED; the messages are copied into the lecture.
  Lean 4.34.1 + Mathlib v4.34.1.
-/

namespace WhichSide
def addL : ℕ → ℕ → ℕ
  | 0, m => m
  | n + 1, m => addL n m + 1

-- With the recursion on the left, the right identity no longer shows.
example (n : ℕ) : addL n 0 = n := rfl
-- And Lean's own `+`, the other way round.
example (n : ℕ) : 0 + n = n := rfl

def fibW (n : ℕ) : ℕ := if n < 2 then n else fibW (n - 1) + fibW (n - 2)
termination_by n
decreasing_by all_goals omega

-- The elaborator will not unfold a well-founded definition.
example : fibW 10 = 55 := by decide
example : fibW 10 = 55 := rfl

-- The elaborator's exponent threshold.
example : 2 ^ 100000 % 7 = 2 := by decide

-- Float has no lawful equality to decide.
example : (0.1 + 0.2 : Float) = 0.3 := by decide
example : LawfulBEq Float := inferInstance
end WhichSide
