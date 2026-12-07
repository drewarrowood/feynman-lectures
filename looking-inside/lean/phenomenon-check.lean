import Mathlib
/-! Lecture 1 checks: before asking what the judge thinks, find out what two of its items say.
Run with Lean 4.34.1 + Mathlib in /workspace/russell-lean-check, 7 December 2026. -/

-- darapti-noimport (keyed UNFAITHFUL; the judge said FAITHFUL at -5.50):
-- with nothing at all in the type, both premises hold and the conclusion fails.
theorem darapti_noimport_fails :
    ¬ (∀ {α : Type} (S P R : α → Prop), (∀ x, S x → P x) → (∀ x, S x → R x) → ∃ x, R x ∧ P x) :=
  fun h => by
    obtain ⟨x, _⟩ := h (α := Empty) (fun _ => True) (fun _ => True) (fun _ => True)
      (fun x => x.elim) (fun x => x.elim)
    exact x.elim

-- darapti-import (keyed FAITHFUL): add "some S exists" and it goes through.
theorem darapti_import_holds {α : Type} (S P R : α → Prop) (hS : ∃ x, S x)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x) : ∃ x, R x ∧ P x :=
  let ⟨x, hx⟩ := hS; ⟨x, h2 x hx, h1 x hx⟩

-- king-russell (keyed FAITHFUL; the judge said UNFAITHFUL at +16.00):
-- Russell's reading is false when there is no king, as the English sentence is.
theorem king_russell_false_without_a_king :
    ¬ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop),
        ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x) :=
  fun h => by
    obtain ⟨_, hk, _⟩ := h (Person := Unit) (fun _ => False) (fun _ => True)
    exact hk

-- king-forall (keyed UNFAITHFUL): the universal reading is *true* when there is no king.
theorem king_forall_true_without_a_king :
    ∀ x : Unit, (fun _ : Unit => False) x → (fun _ : Unit => True) x :=
  fun _ h => h.elim

#print axioms darapti_noimport_fails
#print axioms king_russell_false_without_a_king
