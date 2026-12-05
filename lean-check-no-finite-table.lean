import Mathlib

/-!
  Lean blocks for Lecture 2, "No Finite Table" (reply to Russell's Lecture II,
  "Two Values and a Universe"). Compiled against Lean 4.34.1 + Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-no-finite-table.lean

  Everything here compiles.
-/

namespace NoFiniteTable

open scoped symmDiff

/-! ### A chain of n truth values, 0 = false, n-1 = true, with Heyting operations. -/

def top (n : ℕ) : ℕ := n - 1
def meet (a b : ℕ) : ℕ := min a b
def join (a b : ℕ) : ℕ := max a b
def imp (n a b : ℕ) : ℕ := if a ≤ b then top n else b
def neg (n a : ℕ) : ℕ := imp n a 0
def iff' (n a b : ℕ) : ℕ := meet (imp n a b) (imp n b a)

-- unit test: residuation, the law that makes `imp` the Heyting implication, on chains of 2..5
theorem residuation : ∀ n ∈ [2, 3, 4, 5], ∀ a < n, ∀ b < n, ∀ c < n,
    (meet a b ≤ c ↔ a ≤ imp n b c) := by decide

-- excluded middle: holds on the 2-chain (Boole), fails on the 3-chain
theorem em_two : ∀ a < 2, join a (neg 2 a) = top 2 := by decide
theorem em_three_fails : ¬ ∀ a < 3, join a (neg 3 a) = top 3 := by decide
#eval (List.range 3).map fun a => join a (neg 3 a)

/-! ### Gödel's 1932 formula: with k+1 variables, the join of all pᵢ ↔ pⱼ (i < j). -/

def pairs (k : ℕ) : List (ℕ × ℕ) :=
  (List.range (k + 1)).flatMap fun i => ((List.range (k + 1)).filter (i < ·)).map (i, ·)

def G (n : ℕ) (v : List ℕ) (k : ℕ) : ℕ :=
  (pairs k).foldl (fun acc ij => join acc (iff' n (v.getD ij.1 0) (v.getD ij.2 0))) 0

def assignments (n : ℕ) : ℕ → List (List ℕ)
  | 0 => [[]]
  | m + 1 => (assignments n m).flatMap fun v => (List.range n).map (· :: v)

def validOn (n k : ℕ) : Bool := (assignments n (k + 1)).all fun v => G n v k == top n

-- k+1 variables, n = k truth values: valid (two variables must share a value) ...
-- ... n = k+1 truth values: refuted (give every variable a different value).
#eval [(validOn 2 2, validOn 3 2), (validOn 3 3, validOn 4 3), (validOn 4 4, validOn 5 4)]
#eval (assignments 4 4).length
theorem G3_on_3 : validOn 3 3 = true := by decide +kernel
theorem G3_off_4 : validOn 4 3 = false := by decide +kernel
#eval G 4 [0, 1, 2, 3] 3

/-! ### The pigeonhole argument for every finite Heyting algebra, in Mathlib's classes. -/

theorem goedel_matrix {α : Type} [HeytingAlgebra α] [Fintype α] [DecidableEq α]
    (k : ℕ) (hk : Fintype.card α ≤ k) (f : Fin (k + 1) → α) :
    ((Finset.univ.filter fun ij : Fin (k + 1) × Fin (k + 1) => ij.1 < ij.2).sup
      fun ij => f ij.1 ⇔ f ij.2) = ⊤ := by
  obtain ⟨i, j, hij, hf⟩ := Fintype.exists_ne_map_eq_of_card_lt f (by simp; omega)
  rcases lt_or_gt_of_ne hij with h | h
  · apply top_unique
    calc (⊤ : α) = f i ⇔ f j := by rw [hf, bihimp_self]
      _ ≤ _ := Finset.le_sup (f := fun ij : Fin (k + 1) × Fin (k + 1) => f ij.1 ⇔ f ij.2)
          (b := (i, j)) (Finset.mem_filter.2 ⟨Finset.mem_univ _, h⟩)
  · apply top_unique
    calc (⊤ : α) = f j ⇔ f i := by rw [hf, bihimp_self]
      _ ≤ _ := Finset.le_sup (f := fun ij : Fin (k + 1) × Fin (k + 1) => f ij.1 ⇔ f ij.2)
          (b := (j, i)) (Finset.mem_filter.2 ⟨Finset.mem_univ _, h⟩)

#print axioms goedel_matrix

/-! ### Classically, Gödel's three-variable formula holds; constructively, its double negation does. -/

theorem G2_bool : ∀ p q r : Bool, (p == q) || (p == r) || (q == r) := by decide

theorem G2_classical (p q r : Prop) : (p ↔ q) ∨ (p ↔ r) ∨ (q ↔ r) := by
  by_cases hp : p <;> by_cases hq : q <;> by_cases hr : r <;> simp_all

theorem G2_negneg (p q r : Prop) : ¬¬((p ↔ q) ∨ (p ↔ r) ∨ (q ↔ r)) := by
  intro h
  have npq : ¬(p ↔ q) := fun e => h (Or.inl e)
  have npr : ¬(p ↔ r) := fun e => h (Or.inr (Or.inl e))
  have nqr : ¬(q ↔ r) := fun e => h (Or.inr (Or.inr e))
  have np : ¬p := fun hp =>
    have nq : ¬q := fun hq => npq ⟨fun _ => hq, fun _ => hp⟩
    have nr : ¬r := fun hr => npr ⟨fun _ => hr, fun _ => hp⟩
    nqr ⟨fun hq => absurd hq nq, fun hr => absurd hr nr⟩
  have nnq : ¬¬q := fun nq => npq ⟨fun hp => absurd hp np, fun hq => absurd hq nq⟩
  have nnr : ¬¬r := fun nr => npr ⟨fun hp => absurd hp np, fun hr => absurd hr nr⟩
  exact nnq fun hq => nnr fun hr => nqr ⟨fun _ => hr, fun _ => hq⟩

#print axioms G2_classical
#print axioms G2_negneg

-- Excluded middle and De Morgan under ¬¬: no axioms at all.
theorem em_negneg (p : Prop) : ¬¬(p ∨ ¬p) := fun h => h (Or.inr fun hp => h (Or.inl hp))
theorem demorgan_negneg (p q : Prop) : ¬¬(¬(p ∧ q) → ¬p ∨ ¬q) := fun h =>
  h fun hnpq => Or.inl fun hp => h fun _ => Or.inr fun hq => hnpq ⟨hp, hq⟩
#print axioms em_negneg
#print axioms demorgan_negneg

end NoFiniteTable
