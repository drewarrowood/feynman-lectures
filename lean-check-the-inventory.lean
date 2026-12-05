import Mathlib

/-!
  Lean blocks for Lecture 9, "The Inventory" (reply to Russell's Lecture IX,
  "Working Backwards"). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-the-inventory.lean

  Everything here compiles. Two things print warnings on purpose: the deliberate
  `sorry` in section 4 (an audited gap, as in Wittgenstein's convention) and the
  deprecated `push_neg` in section 3.
-/

namespace Inventory
/-! 1. De Morgan's hard direction gives weak excluded middle, with no axioms. -/
theorem dm_to_wem (dm : ∀ p q : Prop, ¬ (p ∧ q) → ¬ p ∨ ¬ q) (p : Prop) : ¬ p ∨ ¬ ¬ p :=
  dm p (¬ p) (fun ⟨hp, hnp⟩ => hnp hp)
#print axioms dm_to_wem
theorem dm_classical (p q : Prop) : ¬ (p ∧ q) → ¬ p ∨ ¬ q := by
  intro h; by_cases hp : p
  · exact Or.inr fun hq => h ⟨hp, hq⟩
  · exact Or.inl hp
#print axioms dm_classical
theorem dm_easy (p q : Prop) : ¬ p ∨ ¬ q → ¬ (p ∧ q) := fun h ⟨hp, hq⟩ => h.elim (· hp) (· hq)
#print axioms dm_easy
-- `tauto` proves the hard direction, classically; `itauto` proves the easy ones with no axioms.
theorem dm_tauto (p q : Prop) : ¬ (p ∧ q) → ¬ p ∨ ¬ q := by tauto
theorem dm_easy_itauto (p q : Prop) : ¬ p ∨ ¬ q → ¬ (p ∧ q) := by itauto
theorem nn_em (p : Prop) : ¬ ¬ (p ∨ ¬ p) := by itauto
#print axioms dm_tauto
#print axioms dm_easy_itauto
#print axioms nn_em

/-! A Kripke countermodel: worlds 0 ≤ 1, 0 ≤ 2; p true at 1 only, q true at 2 only. -/
inductive F | var (i : Fin 2) | and (a b : F) | or (a b : F) | imp (a b : F) | bot
deriving DecidableEq
open F
def le : Fin 3 → Fin 3 → Bool := fun w v => w == v || w == 0
def val : Fin 2 → Fin 3 → Bool := fun i w => (i == 0 && w == 1) || (i == 1 && w == 2)
def forces : Fin 3 → F → Bool
  | w, F.var i => val i w
  | w, F.and a b => forces w a && forces w b
  | w, F.or a b => forces w a || forces w b
  | w, F.imp a b => (List.finRange 3).all fun v => !le w v || !forces v a || forces v b
  | _, F.bot => false
def neg (a : F) := imp a bot
def dmHard := imp (neg (and (var 0) (var 1))) (or (neg (var 0)) (neg (var 1)))
def dmEasy := imp (or (neg (var 0)) (neg (var 1))) (neg (and (var 0) (var 1)))
def wem := or (neg (var 0)) (neg (neg (var 0)))
example : forces 0 dmHard = false := by decide
example : forces 0 dmEasy = true := by decide
example : forces 0 wem = false := by decide
-- the order is reflexive and transitive, and the valuation is persistent
example : (∀ w, le w w = true) ∧ ∀ u v w, le u v = true → le v w = true → le u w = true := by decide
example : ∀ i w v, le w v = true → val i w = true → val i v = true := by decide
/-! 2. The sum of the odd numbers, with and without the library. -/
def oddSum : ℕ → ℕ | 0 => 0 | n + 1 => oddSum n + (2 * n + 1)
theorem oddSum_eq : ∀ n, oddSum n = n * n
  | 0 => rfl
  | n + 1 => by
    show oddSum n + (2 * n + 1) = (n + 1) * (n + 1)
    rw [oddSum_eq n, Nat.two_mul, Nat.succ_mul n, Nat.mul_succ, Nat.add_assoc (n * n) n (n + 1), Nat.add_assoc n n 1]
#print axioms oddSum_eq
theorem sum_odds (n : ℕ) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2 := by
  induction n with
  | zero => simp
  | succ k ih => rw [Finset.sum_range_succ, ih]; ring
#print axioms sum_odds
/-! 3. Pushing a negation through a bounded, decidable quantifier. -/
theorem viaPush (h : ¬ ∀ n < 10, n * n ≠ 49) : ∃ n < 10, n * n = 49 := by
  push Not at h; exact h
#print axioms viaPush
theorem viaPushGen (P : ℕ → Prop) [DecidablePred P] (h : ¬ ∀ n < 10, ¬ P n) : ∃ n < 10, P n := by
  push Not at h; exact h
#print axioms viaPushGen
theorem viaDecide : ∃ n < 10, n * n = 49 := by decide
#print axioms viaDecide
theorem viaDec (P : ℕ → Prop) [DecidablePred P] (h : ¬ ∀ n < 10, ¬ P n) : ∃ n < 10, P n :=
  if e : ∃ n < 10, P n then e else absurd (fun n hn hp => e ⟨n, hn, hp⟩) h
#print axioms viaDec
example (f : ℕ → ℕ) (h : ¬ ∀ n, f n ≤ 5) : ∃ n, 5 < f n := by
  push_neg at h
  exact h
/-! 4. The audit: a gap two lemmas down. -/
theorem gap : ∀ n : ℕ, n < 2 ^ n := by
  sorry
theorem uses_gap : 5 < 2 ^ 5 ∧ 3 < 2 ^ 3 := ⟨gap 5, gap 3⟩
theorem closed : 5 < 2 ^ 5 ∧ 3 < 2 ^ 3 := by decide
#print axioms uses_gap
#print axioms closed
end Inventory
