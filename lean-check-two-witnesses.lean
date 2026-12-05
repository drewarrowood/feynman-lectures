import Mathlib

/-!
  Lean blocks for Lecture 8, "Two Witnesses" (reply to Russell's Lecture VIII,
  "The Types Under the Proofs"). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-two-witnesses.lean

  Everything here compiles. `#eval` lines are compiled evaluation, not kernel proofs.
  The kernel run of `dbl (10 ^ 100)` is in the fails file (it takes over a minute to fail).
-/

namespace TwoWitnesses

/-! 1. Two proofs of one existence statement, and the numbers inside them. -/
theorem euclid_lt (n : ℕ) : n < (n.factorial + 1).minFac := by
  have hne : n.factorial + 1 ≠ 1 := by have := Nat.factorial_pos n; omega
  have hp := Nat.minFac_prime hne
  by_contra hle
  have h1 : (n.factorial + 1).minFac ∣ n.factorial := Nat.dvd_factorial hp.pos (not_lt.mp hle)
  have h2 : (n.factorial + 1).minFac ∣ n.factorial + 1 := Nat.minFac_dvd _
  exact hp.one_lt.ne' (Nat.dvd_one.mp ((Nat.dvd_add_right h1).mp h2))

theorem euclid_prime (n : ℕ) : (n.factorial + 1).minFac.Prime :=
  Nat.minFac_prime (by have := Nat.factorial_pos n; omega)

theorem ex_big (n : ℕ) : ∃ p, n < p ∧ p.Prime := ⟨_, euclid_lt n, euclid_prime n⟩

/-- Euclid's construction, kept as data. -/
def euclidSig (n : ℕ) : {p // n < p ∧ p.Prime} := ⟨_, euclid_lt n, euclid_prime n⟩
/-- Gödel's route: search, with the existence proof guaranteeing the search ends. -/
def findSig (n : ℕ) : {p // n < p ∧ p.Prime} := ⟨Nat.find (ex_big n), Nat.find_spec (ex_big n)⟩

#eval (List.range 12).map fun n => ((euclidSig n).val, (findSig n).val)

theorem e3 : (euclidSig 3).val = 7 := by decide +kernel
theorem f3 : (findSig 3).val = 5 := by decide +kernel

-- As data, the two differ.
theorem sigs_differ : euclidSig 3 ≠ findSig 3 := fun h => by
  have := congrArg Subtype.val h
  rw [e3, f3] at this
  omega

-- As propositions, two proofs with different witnesses are the same proof.
example : (⟨7, by norm_num, by norm_num⟩ : ∃ p, 3 < p ∧ p.Prime) = ⟨5, by norm_num, by norm_num⟩ := rfl

-- Nat.find does not care which proof it is given.
theorem find_indep (h h' : ∃ p, 3 < p ∧ p.Prime) : Nat.find h = Nat.find h' := rfl

#print axioms sigs_differ
#print axioms find_indep

/-! 2. The pupil who goes on "in the same way". -/
def dbl (n : ℕ) : ℕ := Nat.rec (motive := fun _ => ℕ) 0 (fun _ ih => ih + 2) n
def pupil (n : ℕ) : ℕ := if n ≤ 1000 then 2 * n else 2 * n + 2 * (n - 1000)

theorem agree_to_1000 : ∀ n < 1001, dbl n = pupil n := by decide +kernel
theorem part_at_1002 : dbl 1002 ≠ pupil 1002 := by decide +kernel
#eval (List.range 5).map fun i => (1000 + i, dbl (1000 + i), pupil (1000 + i))

theorem dbl_eq (n : ℕ) : dbl n = 2 * n := by
  induction n with
  | zero => rfl
  | succ k ih => simp only [dbl] at ih ⊢; rw [ih]; ring

example : dbl (10 ^ 100) = 2 * 10 ^ 100 := dbl_eq _
#print axioms dbl_eq

/-! 3. The motive, generated from the definition. -/
def revAux : List α → List α → List α
  | [], acc => acc
  | x :: xs, acc => revAux xs (x :: acc)

#check @revAux.induct

theorem revAux_fun (l acc : List ℕ) : revAux l acc = l.reverse ++ acc := by
  fun_induction revAux l acc <;> simp_all

/-! 4. Infinity from the declaration. -/
theorem dedekind : Function.Injective Nat.succ ∧ ¬ Function.Surjective Nat.succ :=
  ⟨fun _ _ h => Nat.succ.inj h, fun h => match h 0 with | ⟨_, hm⟩ => Nat.noConfusion hm⟩
#print axioms dedekind

end TwoWitnesses
