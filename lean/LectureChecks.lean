import Mathlib

/-! ## A. The axiom ledger: Bool de Morgan vs Prop de Morgan (Russell, "Two Values and a Universe" §7; Wittgenstein, "One Value Too Many" §3) -/

theorem not_and_eq (a b : Bool) : (!(a && b)) = (!a || !b) := by
  cases a <;> cases b <;> rfl

theorem not_and_iff (p q : Prop) : ¬(p ∧ q) ↔ (¬p ∨ ¬q) := by
  constructor
  · intro h
    by_cases hp : p
    · right; intro hq; exact h ⟨hp, hq⟩
    · left; exact hp
  · rintro (hnp | hnq) ⟨hp, hq⟩
    · exact hnp hp
    · exact hnq hq

-- the easy direction alone
theorem or_to_not_and (p q : Prop) : (¬p ∨ ¬q) → ¬(p ∧ q) := by
  rintro (hnp | hnq) ⟨hp, hq⟩
  · exact hnp hp
  · exact hnq hq

#print axioms not_and_eq
#print axioms not_and_iff
#print axioms or_to_not_and
#print axioms Classical.em
#print axioms Classical.propDecidable

/-! ## B. Proof irrelevance, rfl, and what "shows itself" -/
example (p : Prop) (a b : p) : a = b := rfl
example (n : ℕ) : n + 0 = n := rfl
example : (3 ^ 2 + 4 ^ 2 : ℕ) = 5 ^ 2 := rfl
example : (3 ^ 2 + 4 ^ 2 : ℝ) = 5 ^ 2 := by norm_num

-- expected to FAIL:
example (n : ℕ) : 0 + n = n := rfl
example : (3 ^ 2 + 4 ^ 2 : ℝ) = 5 ^ 2 := rfl

/-! ## C. Reals are not decidable by computation -/
-- expected to FAIL (noncomputable):
#eval decide ((3 : ℝ) = 3)

/-! ## D. Search inside a system: decide vs norm_num on 1,000,003 -/
example : Nat.Prime 97 := by decide
example : Nat.Prime 1000003 := by norm_num
-- expected to FAIL:
example : Nat.Prime 1000003 := by decide

/-! ## E. Bounded checks are not general proofs -/
example : ∀ n < 50, 6 ∣ n * (n + 1) * (n + 2) := by decide
-- Euler's polynomial: prime for n = 0..39
example : ∀ n < 40, Nat.Prime (n ^ 2 + n + 41) := by
  intro n hn
  interval_cases n <;> norm_num
-- ...and the claim for all n is false, at n = 40:
example : ¬ Nat.Prime (40 ^ 2 + 40 + 41) := by norm_num
#eval (40 ^ 2 + 40 + 41, 41 * 41)
-- the pupil who goes on "in the same way": agrees with doubling below 1000
def dbl (n : ℕ) : ℕ := 2 * n
def pupil (n : ℕ) : ℕ := if n < 1000 then 2 * n else 2 * n + 4
example : ∀ n < 1000, dbl n = pupil n := by decide +kernel
example : dbl 1000 ≠ pupil 1000 := by decide
#eval (dbl 1000, pupil 1000)
-- the recursor fixes every value; no room for 1004
example : Nat.rec (motive := fun _ => ℕ) 0 (fun _ ih => ih + 2) 3 = 6 := rfl

/-! ## F. The stuck goal as diagnosis (Russell, "Types Under the Proofs", generalizing) -/
def revAux : List α → List α → List α
  | [], acc => acc
  | x :: xs, acc => revAux xs (x :: acc)

-- expected to FAIL:
theorem revAux_bad (l acc : List ℕ) : revAux l acc = l.reverse ++ acc := by
  induction l with
  | nil => simp [revAux]
  | cons x xs ih => simp [revAux, ih]

theorem revAux_good (l acc : List ℕ) : revAux l acc = l.reverse ++ acc := by
  induction l generalizing acc with
  | nil => simp [revAux]
  | cons x xs ih => simp [revAux, ih]

/-! ## G. The barber (Russell, "Introductory Lecture") -/
theorem no_barber {Person : Type} (shaves : Person → Person → Prop) :
    ¬ ∃ b, ∀ x, shaves b x ↔ ¬ shaves x x := by
  rintro ⟨b, hb⟩
  exact iff_not_self (hb b)

inductive Villager
  | alf
  | barbara
open Villager
def IsMan : Villager → Prop
  | alf => True
  | barbara => False
def Shaves : Villager → Villager → Prop
  | barbara, alf => True
  | _, _ => False
example : ∃ b, ∀ x, IsMan x → (Shaves b x ↔ ¬ Shaves x x) := by
  refine ⟨barbara, ?_⟩
  intro x hx
  cases x <;> simp_all [Shaves, IsMan]
#print axioms no_barber

/-! ## H. Existential import: Darapti fails in the empty model (Russell, "Barbara in the Machine") -/
structure Mdl where
  D : Type
  M : D → Prop
  P : D → Prop
  S : D → Prop

-- Darapti: every M is P; every M is S; therefore some S is P.
def DaraptiHolds (m : Mdl) : Prop :=
  (∀ x, m.M x → m.P x) → (∀ x, m.M x → m.S x) → ∃ x, m.S x ∧ m.P x

-- the empty model: premises hold vacuously, conclusion fails
def emptyMod : Mdl := ⟨Empty, fun _ => False, fun _ => False, fun _ => False⟩
theorem darapti_fails : ¬ DaraptiHolds emptyMod := by
  intro h
  obtain ⟨x, _⟩ := h (fun x => x.elim) (fun x => x.elim)
  exact x.elim
-- with the added assumption that M is non-empty, it is a theorem
theorem darapti_with_import (m : Mdl) (ne : ∃ x, m.M x) : DaraptiHolds m := by
  intro h1 h2
  obtain ⟨x, hx⟩ := ne
  exact ⟨x, h2 x hx, h1 x hx⟩

-- Barbara: every M is P; every S is M; so every S is P
theorem barbara_mood (M P S : α → Prop) (h1 : ∀ x, M x → P x) (h2 : ∀ x, S x → M x) : ∀ x, S x → P x :=
  fun x hs => h1 x (h2 x hs)
#print axioms barbara_mood

/-! ## I. "The statement you meant" -/
def BadPrime (n : ℕ) : Prop := ∀ d, d ∣ n → d = 1 ∨ d = n
theorem one_is_badprime : BadPrime 1 := by
  intro d hd
  left
  exact Nat.dvd_one.mp hd
example : ¬ Nat.Prime 1 := Nat.not_prime_one

/-! ## J. Mathlib conventions (Russell, "What Lean Cannot Do" §5) -/
example : (1 : ℝ) / 0 = 0 := by simp
example : (3 : ℕ) - 5 = 0 := by decide
example : (2 / 3 : ℕ) = 0 := by decide
example : Real.sqrt (-4) = 0 := Real.sqrt_eq_zero_of_nonpos (by norm_num)

/-! ## K. Euclid: the invented object (Russell, "Two Ways to Look for a Proof") -/
theorem euclid (n : ℕ) : ∃ p, n < p ∧ p.Prime := by
  have hne : n.factorial + 1 ≠ 1 := by
    have := Nat.factorial_pos n
    omega
  set p := (n.factorial + 1).minFac with hp
  have hprime : p.Prime := Nat.minFac_prime hne
  refine ⟨p, ?_, hprime⟩
  by_contra hle
  have hle : p ≤ n := not_lt.mp hle
  have hdvd_fact : p ∣ n.factorial := Nat.dvd_factorial hprime.pos hle
  have hdvd_succ : p ∣ n.factorial + 1 := Nat.minFac_dvd _
  have : p ∣ 1 := (Nat.dvd_add_right hdvd_fact).mp hdvd_succ
  exact hprime.one_lt.ne' (Nat.dvd_one.mp this)
#print axioms euclid
