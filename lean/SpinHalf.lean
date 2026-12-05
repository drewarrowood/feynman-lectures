import Mathlib

/-! Quantum logic's smallest counterexample, in the plane of real polarizations.
    Propositions = subspaces; meet = intersection (⊓); join = span of the union (⊔).
    p = "vertical", q = "45°", r = "-45°" -/

open Submodule

abbrev V := Fin 2 → ℝ

def e0 : V := ![1, 0]
def e1 : V := ![1, 1]
def e2 : V := ![1, -1]

def p : Submodule ℝ V := span ℝ {e0}
def q : Submodule ℝ V := span ℝ {e1}
def r : Submodule ℝ V := span ℝ {e2}

lemma inf_pq : p ⊓ q = ⊥ := by
  rw [eq_bot_iff]
  intro x hx
  obtain ⟨hp, hq⟩ := hx
  obtain ⟨a, rfl⟩ := mem_span_singleton.mp hp
  obtain ⟨b, hb⟩ := mem_span_singleton.mp hq
  have h0 := congrFun hb 0
  have h1 := congrFun hb 1
  simp [e0, e1] at h0 h1
  simp [e0]
  -- h0 : b = a ; h1 : b = 0
  linarith

lemma inf_pr : p ⊓ r = ⊥ := by
  rw [eq_bot_iff]
  intro x hx
  obtain ⟨hp, hr⟩ := hx
  obtain ⟨a, rfl⟩ := mem_span_singleton.mp hp
  obtain ⟨b, hb⟩ := mem_span_singleton.mp hr
  have h0 := congrFun hb 0
  have h1 := congrFun hb 1
  simp [e0, e2] at h0 h1
  simp [e0]
  linarith

lemma e0_mem_sup : e0 ∈ q ⊔ r := by
  have h : e0 = (1/2 : ℝ) • e1 + (1/2 : ℝ) • e2 := by
    ext i; fin_cases i <;> simp [e0, e1, e2] <;> norm_num
  rw [h]
  refine add_mem_sup (smul_mem _ _ ?_) (smul_mem _ _ ?_)
  · exact mem_span_singleton_self e1
  · exact mem_span_singleton_self e2

theorem not_distributive : p ⊓ (q ⊔ r) ≠ (p ⊓ q) ⊔ (p ⊓ r) := by
  intro h
  have hmem : e0 ∈ p ⊓ (q ⊔ r) := ⟨mem_span_singleton_self e0, e0_mem_sup⟩
  rw [h, inf_pq, inf_pr, bot_sup_eq] at hmem
  -- hmem : e0 ∈ ⊥
  have : e0 = 0 := by simpa using hmem
  have h0 := congrFun this 0
  simp [e0] at h0

#print axioms not_distributive
