import Mathlib
/-!
Lecture 2 checks, run with Lean 4.34.1 + Mathlib in /workspace/russell-lean-check.
(1) The Q3 renamings are the same statement (repeats results/Q3/Q3_alpha.lean for king-russell).
(2) The proposed misleading-names swap (queue entry Q21) is also the same statement,
    provided the swap moves the binders and not only the body.
(3) The two misleading definitions already in the benchmark: the name says one thing,
    the body says another, and the kernel can tell.
-/
namespace KingRussell
def orig    := ∀ {Person : Type} (KingOfFrance Bald : Person → Prop),
  ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x
def letters := ∀ {Person : Type} (P Q : Person → Prop),
  ∃ x, P x ∧ (∀ y, P y → y = x) ∧ Q x
-- Q21: the predicate that plays the king's part is now *called* Bald, and vice versa.
def swapped := ∀ {Person : Type} (Bald KingOfFrance : Person → Prop),
  ∃ x, Bald x ∧ (∀ y, Bald y → y = x) ∧ KingOfFrance x
example : orig = letters := rfl
example : orig = swapped := rfl
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let v n := (env.find? n).get!.value!
  logInfo m!"alpha-equivalent: letters {(v ``orig).eqv (v ``letters)}, swapped {(v ``orig).eqv (v ``swapped)}"
end KingRussell

namespace BadPrime
/-- A natural number is prime if its only divisors are 1 and itself. -/
def IsPrime' (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
-- The name says "prime". The body lets 1 in.
theorem one_is_prime' : IsPrime' 1 := fun _ hd => Or.inl (Nat.dvd_one.mp hd)
-- So the benchmark statement is true for a silly reason: take p = 1 every time.
theorem t : ∀ n : ℕ, 1 < n → ∃ p, IsPrime' p ∧ p ∣ n :=
  fun n _ => ⟨1, one_is_prime', one_dvd n⟩
#print axioms t
end BadPrime

namespace BadInj
def Inj (f : ℝ → ℝ) : Prop := ∀ x y, x = y → f x = f y
-- The name says "injective". The body holds for every function.
theorem every_f_is_Inj (f : ℝ → ℝ) : Inj f := fun _ _ h => congrArg f h
-- So the benchmark statement `¬ Inj (fun x => x ^ 2)` is false.
theorem t_is_false : ¬ ¬ Inj (fun x : ℝ => x ^ 2) := fun h => h (every_f_is_Inj _)
#print axioms t_is_false
end BadInj
