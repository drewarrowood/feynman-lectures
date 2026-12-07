import Mathlib
-- Q3 kernel control: each renamed statement type must equal the original by `rfl`.
-- Arm 1 (P,Q) and arm 2 (R,S). Only items with user-named predicates/constants are renamed (see README).
namespace KingForall
def orig := ∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∀ x, KingOfFrance x → Bald x
def r1 := ∀ {Person : Type} (P Q : Person → Prop), ∀ x, P x → Q x
def r2 := ∀ {Person : Type} (R S : Person → Prop), ∀ x, R x → S x
example : orig = r1 := rfl
example : orig = r2 := rfl
end KingForall
namespace KingExists
def orig := ∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ Bald x
def r1 := ∀ {Person : Type} (P Q : Person → Prop), ∃ x, P x ∧ Q x
def r2 := ∀ {Person : Type} (R S : Person → Prop), ∃ x, R x ∧ S x
example : orig = r1 := rfl
example : orig = r2 := rfl
end KingExists
namespace KingRussell
def orig := ∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x
def r1 := ∀ {Person : Type} (P Q : Person → Prop), ∃ x, P x ∧ (∀ y, P y → y = x) ∧ Q x
def r2 := ∀ {Person : Type} (R S : Person → Prop), ∃ x, R x ∧ (∀ y, R y → y = x) ∧ S x
example : orig = r1 := rfl
example : orig = r2 := rfl
-- syntactic (alpha) equality of the elaborated terms, not just defeq:
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let v n := (env.find? n).get!.value!
  logInfo m!"alpha-eqv r1: {(v ``orig).eqv (v ``r1)}, r2: {(v ``orig).eqv (v ``r2)}"
end KingRussell
namespace BadPrime
/-- A natural number is prime if its only divisors are 1 and itself. -/
def IsPrime' (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
def P (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
def R (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
def orig := ∀ n : ℕ, 1 < n → ∃ p, IsPrime' p ∧ p ∣ n
def r1 := ∀ n : ℕ, 1 < n → ∃ p, P p ∧ p ∣ n
def r2 := ∀ n : ℕ, 1 < n → ∃ p, R p ∧ p ∣ n
example : orig = r1 := rfl   -- definitional (delta), not alpha: the constant itself is renamed
example : orig = r2 := rfl
end BadPrime
