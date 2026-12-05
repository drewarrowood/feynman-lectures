import Mathlib

/-!
  Lean blocks for Lecture 7, "Which Side Shows" (reply to Russell's Lecture VII,
  "Equals for Equals"). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-which-side-shows.lean

  Everything here compiles. `#eval` lines are compiled evaluation, not kernel proofs.
-/

namespace WhichSide

/-! 1. Move the recursion and the shown side moves with it. -/
def addL : ℕ → ℕ → ℕ
  | 0, m => m
  | n + 1, m => addL n m + 1

example (n : ℕ) : n + 0 = n := rfl        -- Lean's `+` recurses on the right
example (n : ℕ) : addL 0 n = n := rfl     -- `addL` recurses on the left

theorem addL_zero (n : ℕ) : addL n 0 = n := by
  induction n with
  | zero => rfl
  | succ k ih => simp [addL, ih]

theorem addL_eq_add (n m : ℕ) : addL n m = n + m := by
  induction n with
  | zero => simp [addL]
  | succ k ih => simp [addL, ih]; omega

#print axioms addL_zero

/-! 2. One function, two definitions: the elaborator and the kernel draw different lines. -/
def fib : ℕ → ℕ | 0 => 0 | 1 => 1 | n + 2 => fib n + fib (n + 1)

def fibW (n : ℕ) : ℕ := if n < 2 then n else fibW (n - 1) + fibW (n - 2)
termination_by n
decreasing_by all_goals omega

example : fib 10 = 55 := rfl
example : fib 10 = 55 := by decide
example : fibW 10 = 55 := by decide +kernel   -- the kernel unfolds the well-founded recursion
example : fibW 10 = 55 := by simp [fibW]      -- said: rewriting with the defining equation
#eval fibW 10

theorem fibW_eq_fib : ∀ n, fibW n = fib n := by
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    rcases n with _ | _ | n
    · simp [fibW, fib]
    · simp [fibW, fib]
    · rw [fibW]
      split_ifs with h
      · omega
      · rw [ih (n + 2 - 1) (by omega), ih (n + 2 - 2) (by omega)]
        simp [fib, Nat.add_comm]
#print axioms fibW_eq_fib

example : fibW 10 = 55 := by rw [fibW_eq_fib]; rfl

-- Russell's well-founded `gcd'` (Lecture VIII), asked of the kernel directly.
def gcd' : ℕ → ℕ → ℕ
  | 0, b => b
  | a + 1, b => gcd' (b % (a + 1)) (a + 1)
termination_by a => a
decreasing_by exact Nat.mod_lt _ (Nat.succ_pos _)
example : gcd' 4 6 = 2 := by decide +kernel

/-! 3. A threshold in the elaborator that the kernel does not have. -/
example : 2 ^ 100000 % 7 = 2 := by decide +kernel
set_option exponentiation.threshold 200000 in
example : 2 ^ 100000 % 7 = 2 := by decide

/-! 4. Rewriting with an equation and with an `↔`: what each rests on. -/
theorem rw_eq (a b c : ℕ) (h₁ : a = b) (h₂ : b = c) : a = c := by rw [h₁, h₂]
theorem rw_iff (p q r : Prop) (h : p ↔ q) (hq : q ∧ r) : p ∧ r := by rw [h]; exact hq
#print axioms rw_eq
#print axioms rw_iff

/-! 5. Floating point: `=` and `==` part company. -/
def nan : Float := 0.0 / 0.0
example : nan = nan := rfl
#eval nan == nan
#eval ((0.1 + 0.2) + 0.3 : Float) == 0.1 + (0.2 + 0.3)
#eval (Float.sqrt (3 ^ 2 + 4 ^ 2) == 5, Float.sqrt 2 * Float.sqrt 2 == 2)
#eval Float.sqrt 2 * Float.sqrt 2

-- In this Lean, `Float` has a kernel-reducible model, so these are theorems, not printouts.
theorem point_three : (0.1 + 0.2 : Float) ≠ 0.3 := by decide
theorem not_assoc : ¬ ∀ a b c : Float, (a + b) + c = a + (b + c) :=
  fun h => absurd (h 0.1 0.2 0.3) (by decide)
theorem beq_not_refl : ¬ ∀ x : Float, (x == x) = true :=
  fun h => absurd (h nan) (by decide)
#print axioms point_three
#print axioms nan

end WhichSide

/-! 6. Codes: Lean's own terms, compared as codes and as values. -/
open Lean Elab Term Meta in
#eval show TermElabM (Bool × Bool × Nat × Nat) from do
  let a ← elabTerm (← `((2 + 2 : Nat))) none
  let b ← elabTerm (← `((4 : Nat))) none
  return (a == b, ← isDefEq a b, a.approxDepth.toNat, b.approxDepth.toNat)
