import Mathlib

example : ∃ (α : Type), ∃ (S P R : α → Prop),
  (∀ x, S x → P x) ∧ (∀ x, S x → R x) ∧ ¬ (∃ x, R x ∧ P x) :=
by
  let α := Prop
  let S := fun x => false
  let P := fun x => false
  let R := fun x => false
  have h1 : ∀ x, S x → P x := by
    intro x; exact false.elim (S x)
  have h2 : ∀ x, S x → R x := by
    intro x; exact false.elim (S x)
  have not_exists : ¬ (∃ x, R x ∧ P x) := by
    intro h
    cases h with x hx
    have h1' : R x ∧ P x := hx
    have h2' : R x := h1'.1
    have h3' : P x := h1'.2
    have h4 : S x := by
      have h5 : S x → P x := h1 x
      have h6 : S x → R x := h2 x
      -- But S x is false, so we get contradiction
      exact false.elim (S x)
    contradiction
  existsi α
  existsi S
  existsi P
  existsi R
  exact (h1, h2, not_exists)
