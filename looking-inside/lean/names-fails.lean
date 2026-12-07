import Mathlib
/-! Meant to be rejected. A swap made in the body only, with the binders left in place,
is a different statement, and `rfl` refuses it. This is why Q21 must be checked pair by pair. -/
namespace KingRussell
def orig  := ∀ {Person : Type} (KingOfFrance Bald : Person → Prop),
  ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x
def naive := ∀ {Person : Type} (KingOfFrance Bald : Person → Prop),
  ∃ x, Bald x ∧ (∀ y, Bald y → y = x) ∧ KingOfFrance x
example : orig = naive := rfl
end KingRussell
