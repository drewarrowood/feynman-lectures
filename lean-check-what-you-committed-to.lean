import Mathlib

/-!
  Lean blocks for Lecture 0, "What You Committed Yourself To" (reply to Russell's
  Introductory Lecture). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-what-you-committed-to.lean

  Everything here compiles.
-/

-- Russell's two blocks: the theorem, and the contradiction from comprehension.
theorem no_russell_class {α : Type} (mem : α → α → Prop) :
    ¬ ∃ r, ∀ x, mem x r ↔ ¬ mem x x := by
  rintro ⟨r, hr⟩
  exact iff_not_self (hr r)

theorem comprehension_false {α : Type} (mem : α → α → Prop)
    (comprehension : ∀ P : α → Prop, ∃ r, ∀ x, mem x r ↔ P x) : False := by
  obtain ⟨r, hr⟩ := comprehension (fun x => ¬ mem x x)
  exact iff_not_self (hr r)

#print axioms no_russell_class
#print axioms comprehension_false

-- The premise is the whole story: drop it and False is not provable.
-- (A consistency fact; here we only show the premise itself is refutable.)
theorem comprehension_refuted {α : Type} (mem : α → α → Prop) :
    ¬ (∀ P : α → Prop, ∃ r, ∀ x, mem x r ↔ P x) :=
  fun h => comprehension_false mem h

-- The diagonal, done as a calculation on a small case and then in general.
def diag {α : Type} (f : α → α → Bool) : α → Bool := fun j => !(f j j)

theorem diag_not_in_range {α : Type} (f : α → α → Bool) (i : α) : f i ≠ diag f := by
  intro h
  have h2 : f i i = !(f i i) := congrFun h i
  cases hb : f i i <;> rw [hb] at h2 <;> exact absurd h2 (by decide)

-- all 2^4 = 16 functions Fin 2 → (Fin 2 → Bool), checked by the kernel
set_option maxRecDepth 100000 in
example : ∀ f : Fin 2 → Fin 2 → Bool, ∀ i, f i ≠ diag f := by decide

#check @Function.cantor_surjective
#print axioms diag_not_in_range

-- Quantifier order: ∀∃ holds on ℕ, ∃∀ fails.
example : ∀ x : ℕ, ∃ y, x < y := fun x => ⟨x + 1, Nat.lt_succ_self x⟩
example : ¬ ∃ y : ℕ, ∀ x, x < y := by
  rintro ⟨y, hy⟩
  exact lt_irrefl y (hy y)

-- Definite descriptions: both "the barber shaves himself" and
-- "the barber does not shave himself" come out false.
def TheIs {α : Type} (F G : α → Prop) : Prop :=
  ∃ x, (F x ∧ ∀ y, F y → y = x) ∧ G x

theorem both_false {Person : Type} (shaves : Person → Person → Prop) :
    let IsBarber := fun b => ∀ x, shaves b x ↔ ¬ shaves x x
    ¬ TheIs IsBarber (fun b => shaves b b) ∧ ¬ TheIs IsBarber (fun b => ¬ shaves b b) := by
  intro IsBarber
  constructor
  · rintro ⟨b, ⟨hb, _⟩, _⟩
    exact iff_not_self (hb b)
  · rintro ⟨b, ⟨hb, _⟩, _⟩
    exact iff_not_self (hb b)

-- ...while the true contradictory is "not exactly one barber who shaves himself"
theorem contradictory_true {Person : Type} (shaves : Person → Person → Prop) :
    ¬ TheIs (fun b => ∀ x, shaves b x ↔ ¬ shaves x x) (fun b => shaves b b) :=
  (both_false shaves).1

#print axioms both_false

-- What 2 + 2 = 4 rests on depends on how you prove it.
example : (2 : ℕ) + 2 = 4 := rfl
theorem tpf_rfl : (2 : ℕ) + 2 = 4 := rfl
theorem tpf_norm : (2 : ℕ) + 2 = 4 := by norm_num
theorem tpf_decide : (2 : ℕ) + 2 = 4 := by decide
#print axioms tpf_rfl
#print axioms tpf_norm
#print axioms tpf_decide

-- Quantifier order, as Russell states it: ∃∀ gives ∀∃ in general ...
theorem exists_forall_to_forall_exists {α : Type} (L : α → α → Prop) :
    (∃ y, ∀ x, L x y) → ∀ x, ∃ y, L x y :=
  fun ⟨y, hy⟩ x => ⟨y, hy x⟩

-- ... and the converse is refuted by one countermodel: ℕ with <.
theorem converse_refuted :
    ¬ ∀ L : ℕ → ℕ → Prop, (∀ x, ∃ y, L x y) → ∃ y, ∀ x, L x y := by
  intro h
  obtain ⟨y, hy⟩ := h (· < ·) (fun x => ⟨x + 1, Nat.lt_succ_self x⟩)
  exact lt_irrefl y (hy y)

#print axioms exists_forall_to_forall_exists
#print axioms converse_refuted

-- Give "a set of numbers is a member of a set of numbers" a meaning (any meaning)
-- and R becomes definable. The paradox does not come back: R ∈ R is still ill-typed.
section
local instance silly : Membership (Set ℕ) (Set ℕ) := ⟨fun s t => s = t⟩
def R' : Set (Set ℕ) := {x | x ∉ x}
#check R'
theorem R'_empty : R' = ∅ := by
  ext x
  simp only [R', Set.mem_ofPred_eq, Set.mem_empty_iff_false, iff_false, not_not]
  exact rfl
#print axioms R'_empty
end
