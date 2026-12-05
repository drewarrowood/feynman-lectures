import Mathlib

/-!
  Lean blocks for Lecture 5, "Instance by Instance" (reply to Russell's Lecture V,
  "What Lean Cannot Do"). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-instance-by-instance.lean

  Everything here compiles. The section `Poisoned` declares a false axiom ON PURPOSE,
  to measure how far it spreads; nothing outside that section uses it.
-/

namespace InstanceByInstance

/-! ### 1. A universal sentence with decidable instances: Goldbach. -/

def GoldbachAt (n : ℕ) : Prop :=
  n % 2 = 1 ∨ n ≤ 2 ∨ ∃ p ≤ n, p.Prime ∧ (n - p).Prime

instance (n : ℕ) : Decidable (GoldbachAt n) := by unfold GoldbachAt; infer_instance

-- every instance up to 100, checked by the kernel
theorem goldbach_upto_100 : ∀ n ≤ 100, GoldbachAt n := by decide +kernel

-- instances up to 10,000, by compiled evaluation (not kernel-checked)
#eval ((List.range 10001).filter fun n => !decide (GoldbachAt n)).length

/-! ### 2. Getting a number out of a classical proof (Gödel's `Nat.find` point, a new case). -/

-- an existence proof by contradiction: it never names a number
theorem exists_big : ∃ n : ℕ, 10 ^ 6 < 2 ^ n := by
  by_contra h
  push Not at h
  have := h 20
  norm_num at this

def firstBig : ℕ := Nat.find exists_big
#eval firstBig
#print axioms exists_big
#print axioms firstBig

/-! ### 3. "A slip in the definition of a prime" (Russell §3), made concrete. -/

-- intended: 2 ≤ n and every divisor is 1 or n.  Slip: `∧` where `∨` was meant.
def BadPrime (n : ℕ) : Prop := 2 ≤ n ∧ ∀ d ≤ n, d ∣ n → d = 1 ∧ d = n

instance (n : ℕ) : Decidable (BadPrime n) := by unfold BadPrime; infer_instance

-- An open problem: is every Mersenne number 2^p - 1, p prime, squarefree?
-- For BadPrime, Lean certifies it at once.
theorem mersenne_squarefree_bad : ∀ p, BadPrime p → Squarefree (2 ^ p - 1) := by
  rintro p ⟨h2, hd⟩
  have := (hd 1 (by omega) (one_dvd p)).2
  omega

#print axioms mersenne_squarefree_bad

-- The unit test that exposes the slip: no number is a BadPrime.
theorem no_badprime : ∀ n, ¬ BadPrime n := by
  rintro n ⟨h2, hd⟩
  have := (hd 1 (by omega) (one_dvd n)).2
  omega

example : Nat.Prime 7 := by norm_num
example : ¬ BadPrime 7 := by decide

/-! ### 5. Two roads to one theorem, and a third that trusts the compiler. -/

theorem road_rfl : 2 + 2 = 4 := rfl
theorem road_decide : 2 + 2 = 4 := by decide
example : road_rfl = road_decide := rfl
example (p : Prop) (a b : p) : a = b := rfl
#print road_rfl
#print road_decide

theorem road_native : 2 + 2 = 4 := by native_decide
#print axioms road_decide
#print axioms road_native

end InstanceByInstance

/-! ### 4. A false axiom, and how far it reaches. -/

section Poisoned

axiom poison : (2 : ℕ) + 2 = 5

-- From the poison, any proposition whatever: here a Collatz-shaped one.
def collatzStep (n : ℕ) : ℕ := if n % 2 = 0 then n / 2 else 3 * n + 1

theorem collatz_from_poison : ∀ n : ℕ, 0 < n → ∃ k, collatzStep^[k] n = 1 := by
  have : False := by have h := poison; omega
  exact this.elim

theorem anti_collatz_from_poison : ¬ ∀ n : ℕ, 0 < n → ∃ k, collatzStep^[k] n = 1 := by
  have : False := by have h := poison; omega
  exact this.elim

-- A theorem in the same file that does not touch the poison.
theorem clean : (2 : ℕ) + 2 = 4 := rfl

#print axioms collatz_from_poison
#print axioms anti_collatz_from_poison
#print axioms clean

end Poisoned
