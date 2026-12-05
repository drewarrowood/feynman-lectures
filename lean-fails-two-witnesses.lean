import Mathlib

/-!
  Failures cited in Lecture 8, "Two Witnesses". Every declaration here is
  supposed to be REJECTED; the messages are copied into the lecture.
  Lean 4.34.1 + Mathlib v4.34.1.
-/

namespace TwoWitnesses
def revAux : List α → List α → List α
  | [], acc => acc
  | x :: xs, acc => revAux xs (x :: acc)

-- Russell's stuck induction, with the accumulator fixed.
theorem revAux_bad (l acc : List ℕ) : revAux l acc = l.reverse ++ acc := by
  induction l with
  | nil => simp [revAux]
  | cons x xs ih => simp [revAux, ih]

-- A witness taken out of `Prop` by choice is not a program.
def chooseBig' (n : ℕ) : ℕ := Classical.choose (show ∃ p, n < p ∧ p.Prime from Nat.exists_infinite_primes (n + 1) |>.imp fun _ h => ⟨by omega, h.2⟩)

-- And `Exists` will not be taken apart into data.
def witness (h : ∃ p : ℕ, 3 < p ∧ p.Prime) : ℕ := match h with | ⟨p, _⟩ => p

-- The value at 10^100, by running the recursor in the kernel.
def dbl (n : ℕ) : ℕ := Nat.rec (motive := fun _ => ℕ) 0 (fun _ ih => ih + 2) n
example : dbl (10 ^ 100) = 2 * 10 ^ 100 := by decide +kernel
end TwoWitnesses
