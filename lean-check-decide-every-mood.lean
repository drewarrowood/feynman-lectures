import Mathlib

/-!
  Lean blocks for Lecture 1, "Decide Every Mood" (reply to Russell's Lecture I,
  "Barbara in the Machine"). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-decide-every-mood.lean

  Everything here compiles. Russell's `Cat`, `Model`, `holds`, `Valid`, `ValidAr`
  are copied from his lecture unchanged (terms specialised to `Fin 3`: S = 0, M = 1, P = 2).
-/

namespace Mood

inductive Cat (T : Type) where
  | A : T → T → Cat T   -- every S is P
  | E : T → T → Cat T   -- no S is P
  | I : T → T → Cat T   -- some S is P
  | O : T → T → Cat T   -- some S is not P
  deriving DecidableEq, Repr

structure Model (T : Type) where
  D   : Type
  ext : T → D → Prop

variable {T : Type}

def holds (M : Model T) : Cat T → Prop
  | .A s p => ∀ x, M.ext s x → M.ext p x
  | .E s p => ∀ x, M.ext s x → ¬ M.ext p x
  | .I s p => ∃ x, M.ext s x ∧ M.ext p x
  | .O s p => ∃ x, M.ext s x ∧ ¬ M.ext p x

def Valid (prem : List (Cat T)) (concl : Cat T) : Prop :=
  ∀ M : Model T, (∀ φ ∈ prem, holds M φ) → holds M concl

def ValidAr (prem : List (Cat T)) (concl : Cat T) : Prop :=
  ∀ M : Model T, (∀ t, ∃ x, M.ext t x) →
    (∀ φ ∈ prem, holds M φ) → holds M concl

/-! ### The finite search.
  An individual's *kind* is which of S, M, P it falls under: a number c < 8, bit t set
  iff it falls under term t. A model, up to everything `holds` can see, is which kinds
  are inhabited: a number w < 256, bit c set iff kind c is inhabited. -/

def holdsB (w : ℕ) : Cat (Fin 3) → Bool
  | .A s p => (List.range 8).all fun c => !(w.testBit c) || !(c.testBit s) || c.testBit p
  | .E s p => (List.range 8).all fun c => !(w.testBit c) || !(c.testBit s) || !(c.testBit p)
  | .I s p => (List.range 8).any fun c => w.testBit c && c.testBit s && c.testBit p
  | .O s p => (List.range 8).any fun c => w.testBit c && c.testBit s && !(c.testBit p)

def nonemptyB (w : ℕ) : Bool :=
  [0, 1, 2].all fun t => (List.range 8).any fun c => w.testBit c && c.testBit t

def validB (prem : List (Cat (Fin 3))) (concl : Cat (Fin 3)) : Bool :=
  (List.range 256).all fun w => !(prem.all (holdsB w)) || holdsB w concl

def validArB (prem : List (Cat (Fin 3))) (concl : Cat (Fin 3)) : Bool :=
  (List.range 256).all fun w => !(nonemptyB w) || !(prem.all (holdsB w)) || holdsB w concl

/-! ### The bridge: the search is exact. -/

open Classical in
noncomputable def kind (M : Model (Fin 3)) (x : M.D) : ℕ :=
  (if M.ext 0 x then 1 else 0) + (if M.ext 1 x then 2 else 0) + (if M.ext 2 x then 4 else 0)

/-- eight bits packed into one number -/
def enc (b0 b1 b2 b3 b4 b5 b6 b7 : Bool) : ℕ :=
  b0.toNat + 2 * b1.toNat + 4 * b2.toNat + 8 * b3.toNat +
    16 * b4.toNat + 32 * b5.toNat + 64 * b6.toNat + 128 * b7.toNat

-- the encoding, checked on all 256 bit patterns and all 8 positions
lemma enc_bit : ∀ b0 b1 b2 b3 b4 b5 b6 b7 : Bool, ∀ c : Fin 8,
    (enc b0 b1 b2 b3 b4 b5 b6 b7).testBit c = [b0, b1, b2, b3, b4, b5, b6, b7][c] := by
  decide

lemma enc_lt (b0 b1 b2 b3 b4 b5 b6 b7 : Bool) : enc b0 b1 b2 b3 b4 b5 b6 b7 < 256 := by
  unfold enc; cases b0 <;> cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> cases b5 <;>
    cases b6 <;> cases b7 <;> decide

open Classical in
/-- which kinds are inhabited in M, packed into a number < 256 -/
noncomputable def world (M : Model (Fin 3)) : ℕ :=
  let d := fun c => decide (∃ x, kind M x = c)
  enc (d 0) (d 1) (d 2) (d 3) (d 4) (d 5) (d 6) (d 7)

lemma kind_lt (M : Model (Fin 3)) (x : M.D) : kind M x < 8 := by
  unfold kind; split_ifs <;> norm_num

lemma kind_bit (M : Model (Fin 3)) (x : M.D) (t : Fin 3) :
    (kind M x).testBit t = true ↔ M.ext t x := by
  unfold kind
  fin_cases t <;> by_cases h0 : M.ext 0 x <;> by_cases h1 : M.ext 1 x <;>
    by_cases h2 : M.ext 2 x <;> simp_all <;> decide

lemma kind_bit_false (M : Model (Fin 3)) (x : M.D) (t : Fin 3) :
    (kind M x).testBit t = false ↔ ¬ M.ext t x := by
  rw [← kind_bit]; simp

lemma world_bit (M : Model (Fin 3)) (c : ℕ) (hc : c < 8) :
    (world M).testBit c = true ↔ ∃ x, kind M x = c := by
  classical
  have h := enc_bit (decide (∃ x, kind M x = 0)) (decide (∃ x, kind M x = 1))
    (decide (∃ x, kind M x = 2)) (decide (∃ x, kind M x = 3)) (decide (∃ x, kind M x = 4))
    (decide (∃ x, kind M x = 5)) (decide (∃ x, kind M x = 6)) (decide (∃ x, kind M x = 7)) ⟨c, hc⟩
  simp only [world]
  rw [h]
  interval_cases c <;> simp

lemma world_lt (M : Model (Fin 3)) : world M < 256 := enc_lt _ _ _ _ _ _ _ _

lemma all_range_congr {f g : ℕ → Bool} (h : ∀ c < 8, f c = g c) :
    (List.range 8).all f = (List.range 8).all g := by
  rw [show List.range 8 = [0, 1, 2, 3, 4, 5, 6, 7] from rfl]
  simp only [List.all_cons, List.all_nil, h 0 (by norm_num), h 1 (by norm_num), h 2 (by norm_num),
    h 3 (by norm_num), h 4 (by norm_num), h 5 (by norm_num), h 6 (by norm_num), h 7 (by norm_num)]

lemma any_range_congr {f g : ℕ → Bool} (h : ∀ c < 8, f c = g c) :
    (List.range 8).any f = (List.range 8).any g := by
  rw [show List.range 8 = [0, 1, 2, 3, 4, 5, 6, 7] from rfl]
  simp only [List.any_cons, List.any_nil, h 0 (by norm_num), h 1 (by norm_num), h 2 (by norm_num),
    h 3 (by norm_num), h 4 (by norm_num), h 5 (by norm_num), h 6 (by norm_num), h 7 (by norm_num)]

lemma holds_iff (M : Model (Fin 3)) (φ : Cat (Fin 3)) :
    holds M φ ↔ holdsB (world M) φ = true := by
  cases φ with
  | A s p =>
    simp only [holds, holdsB, List.all_eq_true, List.mem_range, Bool.or_eq_true, Bool.not_eq_true']
    constructor
    · intro h c hc
      by_cases hw : (world M).testBit c = true
      · obtain ⟨x, rfl⟩ := (world_bit M c hc).1 hw
        by_cases hs : M.ext s x
        · exact Or.inr ((kind_bit M x p).2 (h x hs))
        · exact Or.inl (Or.inr ((kind_bit_false M x s).2 hs))
      · exact Or.inl (Or.inl (by simpa using hw))
    · intro h x hs
      have := h (kind M x) (kind_lt M x)
      rcases this with (hw | hn) | hp
      · simp [(world_bit M _ (kind_lt M x)).2 ⟨x, rfl⟩] at hw
      · simp [(kind_bit M x s).2 hs] at hn
      · exact (kind_bit M x p).1 hp
  | E s p =>
    simp only [holds, holdsB, List.all_eq_true, List.mem_range, Bool.or_eq_true, Bool.not_eq_true']
    constructor
    · intro h c hc
      by_cases hw : (world M).testBit c = true
      · obtain ⟨x, rfl⟩ := (world_bit M c hc).1 hw
        by_cases hs : M.ext s x
        · exact Or.inr ((kind_bit_false M x p).2 (h x hs))
        · exact Or.inl (Or.inr ((kind_bit_false M x s).2 hs))
      · exact Or.inl (Or.inl (by simpa using hw))
    · intro h x hs hp
      have := h (kind M x) (kind_lt M x)
      rcases this with (hw | hn) | hn
      · simp [(world_bit M _ (kind_lt M x)).2 ⟨x, rfl⟩] at hw
      · simp [(kind_bit M x s).2 hs] at hn
      · simp [(kind_bit M x p).2 hp] at hn
  | I s p =>
    simp only [holds, holdsB, List.any_eq_true, List.mem_range, Bool.and_eq_true]
    constructor
    · rintro ⟨x, hs, hp⟩
      exact ⟨kind M x, kind_lt M x, ⟨(world_bit M _ (kind_lt M x)).2 ⟨x, rfl⟩,
        (kind_bit M x s).2 hs⟩, (kind_bit M x p).2 hp⟩
    · rintro ⟨c, hc, ⟨hw, hs⟩, hp⟩
      obtain ⟨x, rfl⟩ := (world_bit M c hc).1 hw
      exact ⟨x, (kind_bit M x s).1 hs, (kind_bit M x p).1 hp⟩
  | O s p =>
    simp only [holds, holdsB, List.any_eq_true, List.mem_range, Bool.and_eq_true, Bool.not_eq_true']
    constructor
    · rintro ⟨x, hs, hp⟩
      exact ⟨kind M x, kind_lt M x, ⟨(world_bit M _ (kind_lt M x)).2 ⟨x, rfl⟩,
        (kind_bit M x s).2 hs⟩, (kind_bit_false M x p).2 hp⟩
    · rintro ⟨c, hc, ⟨hw, hs⟩, hp⟩
      obtain ⟨x, rfl⟩ := (world_bit M c hc).1 hw
      exact ⟨x, (kind_bit M x s).1 hs, (kind_bit_false M x p).1 hp⟩

/-- The countermodel built from a world code: its individuals are the inhabited kinds. -/
def modelOf (w : ℕ) : Model (Fin 3) where
  D := {c : Fin 8 // w.testBit c = true}
  ext t c := (c.1 : ℕ).testBit t = true

lemma world_modelOf (w : ℕ) (_hw : w < 256) (c : ℕ) (hc : c < 8) :
    (world (modelOf w)).testBit c = w.testBit c := by
  have key : ∀ x : (modelOf w).D, kind (modelOf w) x = (x.1 : ℕ) := by
    intro x
    have ext3 : ∀ a < 8, ∀ b < 8, a.testBit 0 = b.testBit 0 → a.testBit 1 = b.testBit 1 →
        a.testBit 2 = b.testBit 2 → a = b := by decide
    have hb : ∀ t : Fin 3, (kind (modelOf w) x).testBit t = (x.1 : ℕ).testBit t := fun t => by
      rw [Bool.eq_iff_iff, kind_bit]; rfl
    exact ext3 _ (kind_lt _ x) _ x.1.2 (hb 0) (hb 1) (hb 2)
  rw [Bool.eq_iff_iff, world_bit _ c hc]
  constructor
  · rintro ⟨x, hx⟩; rw [key] at hx; subst hx; exact x.2
  · intro h; exact ⟨(⟨⟨c, hc⟩, h⟩ : (modelOf w).D), key _⟩

-- holdsB only reads bits 0..7 of w, so it agrees on w and world (modelOf w)
lemma holdsB_congr (w w' : ℕ) (h : ∀ c < 8, w.testBit c = w'.testBit c) (φ : Cat (Fin 3)) :
    holdsB w φ = holdsB w' φ := by
  cases φ <;> simp only [holdsB]
  · exact all_range_congr fun c hc => by rw [h c hc]
  · exact all_range_congr fun c hc => by rw [h c hc]
  · exact any_range_congr fun c hc => by rw [h c hc]
  · exact any_range_congr fun c hc => by rw [h c hc]

lemma nonemptyB_congr (w w' : ℕ) (h : ∀ c < 8, w.testBit c = w'.testBit c) :
    nonemptyB w = nonemptyB w' := by
  simp only [nonemptyB]
  apply List.all_congr rfl; intro t
  exact any_range_congr fun c hc => by rw [h c hc]

theorem valid_iff (prem : List (Cat (Fin 3))) (concl : Cat (Fin 3)) :
    Valid prem concl ↔ validB prem concl = true := by
  constructor
  · intro hv
    simp only [validB, List.all_eq_true, List.mem_range, Bool.or_eq_true, Bool.not_eq_true']
    intro w hw
    by_cases hp : prem.all (holdsB w) = true
    · right
      have hagree := fun c hc => (world_modelOf w hw c hc).symm
      rw [holdsB_congr w _ hagree, ← holds_iff]
      apply hv
      intro φ hφ
      rw [holds_iff, ← holdsB_congr w _ hagree]
      exact List.all_eq_true.1 hp φ hφ
    · left; simpa using hp
  · intro hb M hprem
    simp only [validB, List.all_eq_true, List.mem_range, Bool.or_eq_true, Bool.not_eq_true'] at hb
    rcases hb (world M) (world_lt M) with h | h
    · exfalso
      have : prem.all (holdsB (world M)) = true :=
        List.all_eq_true.2 fun φ hφ => (holds_iff M φ).1 (hprem φ hφ)
      simp [this] at h
    · exact (holds_iff M concl).2 h

lemma nonempty_iff (M : Model (Fin 3)) :
    (∀ t, ∃ x, M.ext t x) ↔ nonemptyB (world M) = true := by
  simp only [nonemptyB, List.all_eq_true, List.any_eq_true, List.mem_range, Bool.and_eq_true,
    List.mem_cons, List.not_mem_nil, or_false]
  constructor
  · rintro h t ht
    have ht3 : t < 3 := by rcases ht with rfl | rfl | rfl <;> norm_num
    obtain ⟨x, hx⟩ := h ⟨t, ht3⟩
    exact ⟨kind M x, kind_lt M x, (world_bit M _ (kind_lt M x)).2 ⟨x, rfl⟩,
      by simpa using (kind_bit M x ⟨t, ht3⟩).2 hx⟩
  · intro h t
    obtain ⟨c, hc, hw, ht⟩ := h t (by fin_cases t <;> simp)
    obtain ⟨x, rfl⟩ := (world_bit M c hc).1 hw
    exact ⟨x, (kind_bit M x t).1 ht⟩

theorem validAr_iff (prem : List (Cat (Fin 3))) (concl : Cat (Fin 3)) :
    ValidAr prem concl ↔ validArB prem concl = true := by
  constructor
  · intro hv
    simp only [validArB, List.all_eq_true, List.mem_range, Bool.or_eq_true, Bool.not_eq_true']
    intro w hw
    have hagree := fun c hc => (world_modelOf w hw c hc).symm
    by_cases hn : nonemptyB w = true
    · by_cases hp : prem.all (holdsB w) = true
      · right
        rw [holdsB_congr w _ hagree, ← holds_iff]
        apply hv
        · rw [nonempty_iff, ← nonemptyB_congr w _ hagree]; exact hn
        · intro φ hφ
          rw [holds_iff, ← holdsB_congr w _ hagree]
          exact List.all_eq_true.1 hp φ hφ
      · left; right; simpa using hp
    · left; left; simpa using hn
  · intro hb M hne hprem
    simp only [validArB, List.all_eq_true, List.mem_range, Bool.or_eq_true, Bool.not_eq_true'] at hb
    rcases hb (world M) (world_lt M) with (h | h) | h
    · simp [(nonempty_iff M).1 hne] at h
    · have : prem.all (holdsB (world M)) = true :=
        List.all_eq_true.2 fun φ hφ => (holds_iff M φ).1 (hprem φ hφ)
      simp [this] at h
    · exact (holds_iff M concl).2 h

/-! ### All 256 syllogisms: 4 figures × 4³ moods. -/

def form : Fin 4 → Fin 3 → Fin 3 → Cat (Fin 3)
  | 0 => .A | 1 => .E | 2 => .I | 3 => .O

-- S = 0, M = 1, P = 2.  Figure 1: M–P, S–M; 2: P–M, S–M; 3: M–P, M–S; 4: P–M, M–S.
def syl (fig : Fin 4) (a b c : Fin 4) : List (Cat (Fin 3)) × Cat (Fin 3) :=
  let (maj, mnr) : (Fin 3 × Fin 3) × (Fin 3 × Fin 3) :=
    match fig with
    | 0 => ((1, 2), (0, 1)) | 1 => ((2, 1), (0, 1))
    | 2 => ((1, 2), (1, 0)) | 3 => ((2, 1), (1, 0))
  ([form a maj.1 maj.2, form b mnr.1 mnr.2], form c 0 2)

def letter : Fin 4 → Char | 0 => 'A' | 1 => 'E' | 2 => 'I' | 3 => 'O'

def all256 : List (Fin 4 × Fin 4 × Fin 4 × Fin 4) :=
  (List.finRange 4).flatMap fun f => (List.finRange 4).flatMap fun a =>
    (List.finRange 4).flatMap fun b => (List.finRange 4).map fun c => (f, a, b, c)

def name (m : Fin 4 × Fin 4 × Fin 4 × Fin 4) : String :=
  s!"{(m.1 : ℕ) + 1}-{letter m.2.1}{letter m.2.2.1}{letter m.2.2.2}"

def modernValid : List String :=
  (all256.filter fun m => validB (syl m.1 m.2.1 m.2.2.1 m.2.2.2).1 (syl m.1 m.2.1 m.2.2.1 m.2.2.2).2).map name

def aristValid : List String :=
  (all256.filter fun m => validArB (syl m.1 m.2.1 m.2.2.1 m.2.2.2).1 (syl m.1 m.2.1 m.2.2.1 m.2.2.2).2).map name

#eval all256.length
#eval modernValid
#eval aristValid.length
#eval aristValid.filter (· ∉ modernValid)

theorem fifteen : modernValid.length = 15 := by decide +kernel
theorem twentyfour : aristValid.length = 24 := by decide +kernel

-- Darapti (3-AAI): invalid, valid with import, and both facts are about Russell's own definitions.
theorem darapti_not_valid : ¬ Valid (syl 2 0 0 2).1 (syl 2 0 0 2).2 := by
  rw [valid_iff]; decide +kernel
theorem darapti_validAr : ValidAr (syl 2 0 0 2).1 (syl 2 0 0 2).2 := by
  rw [validAr_iff]; decide +kernel
theorem barbara_valid : Valid (syl 0 0 0 0).1 (syl 0 0 0 0).2 := by
  rw [valid_iff]; decide +kernel

-- the countermodels the search finds for Darapti: which kinds are inhabited (bit c = kind c)
#eval ((List.range 256).filter fun w =>
  (syl 2 0 0 2).1.all (holdsB w) && !(holdsB w (syl 2 0 0 2).2)).length
#eval (List.range 256).find? fun w => (syl 2 0 0 2).1.all (holdsB w) && !(holdsB w (syl 2 0 0 2).2)

#print axioms valid_iff
#print axioms fifteen
#print axioms darapti_not_valid

end Mood
