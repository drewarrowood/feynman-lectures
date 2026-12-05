import Mathlib

/-!
  Failures cited in Lecture 5, "Instance by Instance". Every declaration here is
  supposed to be REJECTED; the messages are copied into the lecture.
  Lean 4.34.1 + Mathlib v4.34.1.
-/

def GoldbachAt (n : ℕ) : Prop :=
  n % 2 = 1 ∨ n ≤ 2 ∨ ∃ p ≤ n, p.Prime ∧ (n - p).Prime

instance (n : ℕ) : Decidable (GoldbachAt n) := by unfold GoldbachAt; infer_instance

-- Each instance can be decided; the universal sentence cannot be decided this way.
example : ∀ n, GoldbachAt n := by decide

-- A search needs a test it can run. With only classical decidability, no code.
def firstWitness (P : ℕ → Prop) (h : ∃ n, P n) : ℕ :=
  @Nat.find P (Classical.decPred P) h
