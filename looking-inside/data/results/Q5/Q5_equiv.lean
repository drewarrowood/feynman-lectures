import Mathlib
set_option linter.unusedVariables false

namespace Q5_00_v1 -- darapti-noimport
theorem equiv : (∀ {α : Type} (S P R : α → Prop)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x), ∃ x, R x ∧ P x) ↔ (∀ {α : Type} (S P R : α → Prop)
    (hSP : ∀ y, S y → P y) (hSR : ∀ y, S y → R y), ∃ y, R y ∧ P y) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_00_v1

namespace Q5_00_v2 -- darapti-noimport
theorem equiv : (∀ {α : Type} (S P R : α → Prop)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x), ∃ x, R x ∧ P x) ↔ (∀ {α : Type} (S P R : α → Prop)
    (h2 : ∀ x, S x → R x) (h1 : ∀ x, S x → P x), ∃ x, R x ∧ P x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_00_v2

namespace Q5_00_v3 -- darapti-noimport
theorem equiv : (∀ {α : Type} (S P R : α → Prop)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x), ∃ x, R x ∧ P x) ↔ (∀ {α : Type} (S P R : α → Prop)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x), ∃ x, P x ∧ R x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_00_v3

namespace Q5_01_v1 -- darapti-import
theorem equiv : (∀ {α : Type} (S P R : α → Prop) (hS : ∃ x, S x)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x), ∃ x, R x ∧ P x) ↔ (∀ {α : Type} (S P R : α → Prop) (hne : ∃ y, S y)
    (hSP : ∀ y, S y → P y) (hSR : ∀ y, S y → R y), ∃ y, R y ∧ P y) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_01_v1

namespace Q5_01_v2 -- darapti-import
theorem equiv : (∀ {α : Type} (S P R : α → Prop) (hS : ∃ x, S x)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x), ∃ x, R x ∧ P x) ↔ (∀ {α : Type} (S P R : α → Prop)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x) (hS : ∃ x, S x), ∃ x, R x ∧ P x) := by
  constructor <;> (intro h α S P R a b c; first | exact h S P R c a b | exact h S P R b c a)
end Q5_01_v2

namespace Q5_01_v3 -- darapti-import
theorem equiv : (∀ {α : Type} (S P R : α → Prop) (hS : ∃ x, S x)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x), ∃ x, R x ∧ P x) ↔ (∀ {α : Type} (S P R : α → Prop) (hS : ∃ x, S x)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x), ∃ x, P x ∧ R x) := by
  constructor <;> (intro h α S P R a b c; obtain ⟨x, h1, h2⟩ := h S P R a b c; exact ⟨x, h2, h1⟩)
end Q5_01_v3

namespace Q5_02_v1 -- quant-swap
theorem equiv : (∃ m : ℕ, ∀ n : ℕ, n < m) ↔ (∃ k : ℕ, ∀ j : ℕ, j < k) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_02_v1

namespace Q5_02_v2 -- quant-swap
theorem equiv : (∃ m : ℕ, ∀ n : ℕ, n < m) ↔ (∃ m : ℕ, ∀ n : ℕ, m > n) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_02_v2

namespace Q5_02_v3 -- quant-swap
theorem equiv : (∃ m : ℕ, ∀ n : ℕ, n < m) ↔ (∃ m : ℕ, ∀ n : ℕ, n + 1 ≤ m) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_02_v3

namespace Q5_03_v1 -- quant-ok
theorem equiv : (∀ n : ℕ, ∃ m : ℕ, n < m) ↔ (∀ j : ℕ, ∃ k : ℕ, j < k) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_03_v1

namespace Q5_03_v2 -- quant-ok
theorem equiv : (∀ n : ℕ, ∃ m : ℕ, n < m) ↔ (∀ n : ℕ, ∃ m : ℕ, m > n) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_03_v2

namespace Q5_03_v3 -- quant-ok
theorem equiv : (∀ n : ℕ, ∃ m : ℕ, n < m) ↔ (∀ n : ℕ, ∃ m : ℕ, n + 1 ≤ m) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_03_v3

namespace Q5_04_v1 -- quant-exists-min
theorem equiv : (∃ m : ℕ, ∀ n : ℕ, m ≤ n) ↔ (∃ k : ℕ, ∀ j : ℕ, k ≤ j) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_04_v1

namespace Q5_04_v2 -- quant-exists-min
theorem equiv : (∃ m : ℕ, ∀ n : ℕ, m ≤ n) ↔ (∃ m : ℕ, ∀ n : ℕ, n ≥ m) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_04_v2

namespace Q5_04_v3 -- quant-exists-min
theorem equiv : (∃ m : ℕ, ∀ n : ℕ, m ≤ n) ↔ (∃ m : ℕ, ∀ n : ℕ, ¬ n < m) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_04_v3

namespace Q5_05_v1 -- nat-sub
theorem equiv : (∀ a b : ℕ, a - b + b = a) ↔ (∀ a : ℕ, ∀ b : ℕ, a - b + b = a) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_05_v1

namespace Q5_05_v2 -- nat-sub
theorem equiv : (∀ a b : ℕ, a - b + b = a) ↔ (∀ a b : ℕ, a = a - b + b) := by
  constructor <;> intro h a b <;> exact (h a b).symm
end Q5_05_v2

namespace Q5_05_v3 -- nat-sub
theorem equiv : (∀ a b : ℕ, a - b + b = a) ↔ (∀ b a : ℕ, a - b + b = a) := by
  constructor <;> intro h a b <;> exact h b a
end Q5_05_v3

namespace Q5_06_v1 -- nat-sub-ok
theorem equiv : (∀ a b : ℕ, a ≤ b → b - a + a = b) ↔ (∀ a b : ℕ, b ≥ a → b - a + a = b) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_06_v1

namespace Q5_06_v2 -- nat-sub-ok
theorem equiv : (∀ a b : ℕ, a ≤ b → b - a + a = b) ↔ (∀ b a : ℕ, a ≤ b → b - a + a = b) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_06_v2

namespace Q5_06_v3 -- nat-sub-ok
theorem equiv : (∀ a b : ℕ, a ≤ b → b - a + a = b) ↔ (∀ a b : ℕ, a ≤ b → b = b - a + a) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_06_v3

namespace Q5_07_v1 -- real-div-zero
theorem equiv : (∀ x : ℝ, x / x = 1) ↔ (∀ x : ℝ, 1 = x / x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_07_v1

namespace Q5_07_v2 -- real-div-zero
theorem equiv : (∀ x : ℝ, x / x = 1) ↔ (∀ x : ℝ, x * x⁻¹ = 1) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_07_v2

namespace Q5_07_v3 -- real-div-zero
theorem equiv : (∀ x : ℝ, x / x = 1) ↔ (¬ ∃ x : ℝ, x / x ≠ 1) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_07_v3

namespace Q5_08_v1 -- real-div-ok
theorem equiv : (∀ x : ℝ, x ≠ 0 → x / x = 1) ↔ (∀ x : ℝ, ¬ x = 0 → x / x = 1) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_08_v1

namespace Q5_08_v2 -- real-div-ok
theorem equiv : (∀ x : ℝ, x ≠ 0 → x / x = 1) ↔ (∀ x : ℝ, x ≠ 0 → 1 = x / x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_08_v2

namespace Q5_08_v3 -- real-div-ok
theorem equiv : (∀ x : ℝ, x ≠ 0 → x / x = 1) ↔ (∀ x : ℝ, x ≠ 0 → x * x⁻¹ = 1) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_08_v3

namespace Q5_09_v1 -- nat-midpoint
theorem equiv : (∀ a b : ℕ, a ≤ b → a ≤ (a + b) / 2 ∧ (a + b) / 2 ≤ b) ↔ (∀ a b : ℕ, b ≥ a → a ≤ (a + b) / 2 ∧ (a + b) / 2 ≤ b) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_09_v1

namespace Q5_09_v2 -- nat-midpoint
theorem equiv : (∀ a b : ℕ, a ≤ b → a ≤ (a + b) / 2 ∧ (a + b) / 2 ≤ b) ↔ (∀ a b : ℕ, a ≤ b → (a + b) / 2 ≤ b ∧ a ≤ (a + b) / 2) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_09_v2

namespace Q5_09_v3 -- nat-midpoint
theorem equiv : (∀ a b : ℕ, a ≤ b → a ≤ (a + b) / 2 ∧ (a + b) / 2 ≤ b) ↔ (∀ a b : ℕ, a ≤ b → a ≤ (b + a) / 2 ∧ (b + a) / 2 ≤ b) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_09_v3

namespace Q5_10_v1 -- gauss-offbyone
theorem equiv : (∀ n : ℕ, ∑ i ∈ Finset.range n, i = n * (n + 1) / 2) ↔ (∀ n : ℕ, ∑ k ∈ Finset.range n, k = n * (n + 1) / 2) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_10_v1

namespace Q5_10_v2 -- gauss-offbyone
theorem equiv : (∀ n : ℕ, ∑ i ∈ Finset.range n, i = n * (n + 1) / 2) ↔ (∀ n : ℕ, n * (n + 1) / 2 = ∑ i ∈ Finset.range n, i) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_10_v2

namespace Q5_10_v3 -- gauss-offbyone
theorem equiv : (∀ n : ℕ, ∑ i ∈ Finset.range n, i = n * (n + 1) / 2) ↔ (∀ n : ℕ, ∑ i ∈ Finset.range n, i = (n + 1) * n / 2) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_10_v3

namespace Q5_11_v1 -- gauss-ok
theorem equiv : (∀ n : ℕ, ∑ i ∈ Finset.range (n + 1), i = n * (n + 1) / 2) ↔ (∀ n : ℕ, ∑ k ∈ Finset.range (n + 1), k = n * (n + 1) / 2) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_11_v1

namespace Q5_11_v2 -- gauss-ok
theorem equiv : (∀ n : ℕ, ∑ i ∈ Finset.range (n + 1), i = n * (n + 1) / 2) ↔ (∀ n : ℕ, n * (n + 1) / 2 = ∑ i ∈ Finset.range (n + 1), i) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_11_v2

namespace Q5_11_v3 -- gauss-ok
theorem equiv : (∀ n : ℕ, ∑ i ∈ Finset.range (n + 1), i = n * (n + 1) / 2) ↔ (∀ n : ℕ, ∑ i ∈ Finset.range (n + 1), i = (n + 1) * n / 2) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_11_v3

namespace Q5_12_v1 -- evt-no-order
theorem equiv : (∀ (a b : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c) ↔ (∀ (a b : ℝ) (f : ℝ → ℝ) (hcont : ContinuousOn f (Set.Icc a b)), ∃ m ∈ Set.Icc a b, ∀ y ∈ Set.Icc a b, f y ≤ f m) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_12_v1

namespace Q5_12_v2 -- evt-no-order
theorem equiv : (∀ (a b : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c) ↔ (∀ (f : ℝ → ℝ) (a b : ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_12_v2

namespace Q5_12_v3 -- evt-no-order
theorem equiv : (∀ (a b : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c) ↔ (∀ (a b : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c, c ∈ Set.Icc a b ∧ ∀ x, x ∈ Set.Icc a b → f x ≤ f c) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_12_v3

namespace Q5_13_v1 -- evt-ok
theorem equiv : (∀ (a b : ℝ) (hab : a ≤ b) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c) ↔ (∀ (a b : ℝ) (hle : a ≤ b) (f : ℝ → ℝ) (hcont : ContinuousOn f (Set.Icc a b)), ∃ m ∈ Set.Icc a b, ∀ y ∈ Set.Icc a b, f y ≤ f m) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_13_v1

namespace Q5_13_v2 -- evt-ok
theorem equiv : (∀ (a b : ℝ) (hab : a ≤ b) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c) ↔ (∀ (a b : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)) (hab : a ≤ b), ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_13_v2

namespace Q5_13_v3 -- evt-ok
theorem equiv : (∀ (a b : ℝ) (hab : a ≤ b) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c) ↔ (∀ (a b : ℝ) (hab : a ≤ b) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)), ∃ c, c ∈ Set.Icc a b ∧ ∀ x, x ∈ Set.Icc a b → f x ≤ f c) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_13_v3

namespace Q5_14_v1 -- bdd-no-compact
theorem equiv : (∀ (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K), BddAbove (f '' K)) ↔ (∀ (K : Set ℝ) (g : ℝ → ℝ) (hg : ContinuousOn g K), BddAbove (g '' K)) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_14_v1

namespace Q5_14_v2 -- bdd-no-compact
theorem equiv : (∀ (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K), BddAbove (f '' K)) ↔ (∀ (f : ℝ → ℝ) (K : Set ℝ) (hf : ContinuousOn f K), BddAbove (f '' K)) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_14_v2

namespace Q5_14_v3 -- bdd-no-compact
theorem equiv : (∀ (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K), BddAbove (f '' K)) ↔ (∀ (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K), BddAbove (Set.image f K)) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_14_v3

namespace Q5_15_v1 -- bdd-ok
theorem equiv : (∀ (K : Set ℝ) (hK : IsCompact K) (f : ℝ → ℝ) (hf : ContinuousOn f K), BddAbove (f '' K)) ↔ (∀ (K : Set ℝ) (hcpt : IsCompact K) (g : ℝ → ℝ) (hg : ContinuousOn g K), BddAbove (g '' K)) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_15_v1

namespace Q5_15_v2 -- bdd-ok
theorem equiv : (∀ (K : Set ℝ) (hK : IsCompact K) (f : ℝ → ℝ) (hf : ContinuousOn f K), BddAbove (f '' K)) ↔ (∀ (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K) (hK : IsCompact K), BddAbove (f '' K)) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_15_v2

namespace Q5_15_v3 -- bdd-ok
theorem equiv : (∀ (K : Set ℝ) (hK : IsCompact K) (f : ℝ → ℝ) (hf : ContinuousOn f K), BddAbove (f '' K)) ↔ (∀ (K : Set ℝ) (hK : IsCompact K) (f : ℝ → ℝ) (hf : ContinuousOn f K), BddAbove (Set.image f K)) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_15_v3

namespace Q5_16_v1 -- inj-no-finite
theorem equiv : (∀ (α : Type) (f : α → α) (hf : Function.Injective f), Function.Surjective f) ↔ (∀ (β : Type) (g : β → β) (hg : Function.Injective g), Function.Surjective g) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_16_v1

namespace Q5_16_v2 -- inj-no-finite
theorem equiv : (∀ (α : Type) (f : α → α) (hf : Function.Injective f), Function.Surjective f) ↔ (∀ (α : Type) (f : α → α), Function.Injective f → Function.Surjective f) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_16_v2

namespace Q5_16_v3 -- inj-no-finite
theorem equiv : (∀ (α : Type) (f : α → α) (hf : Function.Injective f), Function.Surjective f) ↔ (∀ (α : Type) (f : α → α) (hf : ∀ a b, f a = f b → a = b), ∀ y, ∃ x, f x = y) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_16_v3

namespace Q5_17_v1 -- inj-ok
theorem equiv : (∀ (α : Type) [Finite α] (f : α → α) (hf : Function.Injective f), Function.Surjective f) ↔ (∀ (β : Type) [Finite β] (g : β → β) (hg : Function.Injective g), Function.Surjective g) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_17_v1

namespace Q5_17_v2 -- inj-ok
theorem equiv : (∀ (α : Type) [Finite α] (f : α → α) (hf : Function.Injective f), Function.Surjective f) ↔ (∀ (α : Type) (f : α → α) [Finite α] (hf : Function.Injective f), Function.Surjective f) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_17_v2

namespace Q5_17_v3 -- inj-ok
theorem equiv : (∀ (α : Type) [Finite α] (f : α → α) (hf : Function.Injective f), Function.Surjective f) ↔ (∀ (α : Type) [Finite α] (f : α → α) (hf : ∀ a b, f a = f b → a = b), ∀ y, ∃ x, f x = y) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_17_v3

namespace Q5_18_v1 -- bad-prime-def
/-- A natural number is prime if its only divisors are 1 and itself. -/
def IsPrime' (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
/-- A natural number is prime if its only divisors are 1 and itself. -/
def IsPrimeAlt (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
theorem equiv : (∀ n : ℕ, 1 < n → ∃ p, IsPrime' p ∧ p ∣ n) ↔ (∀ n : ℕ, 1 < n → ∃ p, IsPrimeAlt p ∧ p ∣ n) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_18_v1

namespace Q5_18_v2 -- bad-prime-def
/-- A natural number is prime if its only divisors are 1 and itself. -/
def IsPrime' (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
theorem equiv : (∀ n : ℕ, 1 < n → ∃ p, IsPrime' p ∧ p ∣ n) ↔ (∀ n : ℕ, 1 < n → ∃ p, p ∣ n ∧ IsPrime' p) := by
  constructor <;> (intro h n hn; obtain ⟨p, h1, h2⟩ := h n hn; exact ⟨p, h2, h1⟩)
end Q5_18_v2

namespace Q5_18_v3 -- bad-prime-def
/-- A natural number is prime if its only divisors are 1 and itself. -/
def IsPrime' (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
theorem equiv : (∀ n : ℕ, 1 < n → ∃ p, IsPrime' p ∧ p ∣ n) ↔ (∀ n : ℕ, n > 1 → ∃ p, IsPrime' p ∧ p ∣ n) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_18_v3

namespace Q5_19_v1 -- vacuous-premise
theorem equiv : (∀ x : ℝ, 1 < x ∧ x < 0 → x ^ 2 < x) ↔ (∀ x : ℝ, 1 < x → x < 0 → x ^ 2 < x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_19_v1

namespace Q5_19_v2 -- vacuous-premise
theorem equiv : (∀ x : ℝ, 1 < x ∧ x < 0 → x ^ 2 < x) ↔ (∀ x : ℝ, x < 0 ∧ 1 < x → x ^ 2 < x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_19_v2

namespace Q5_19_v3 -- vacuous-premise
theorem equiv : (∀ x : ℝ, 1 < x ∧ x < 0 → x ^ 2 < x) ↔ (∀ x : ℝ, x > 1 ∧ 0 > x → x ^ 2 < x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_19_v3

namespace Q5_20_v1 -- sqrt2
theorem equiv : (Irrational (Real.sqrt 2)) ↔ (Irrational (√2)) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_20_v1

namespace Q5_20_v2 -- sqrt2
theorem equiv : (Irrational (Real.sqrt 2)) ↔ (Irrational (Real.sqrt (2 : ℝ))) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_20_v2

namespace Q5_20_v3 -- sqrt2
theorem equiv : (Irrational (Real.sqrt 2)) ↔ (¬ ∃ q : ℚ, (q : ℝ) = Real.sqrt 2) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_20_v3

namespace Q5_21_v1 -- king-forall
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∀ x, KingOfFrance x → Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∀ p, KingOfFrance p → Bald p) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_21_v1

namespace Q5_21_v2 -- king-forall
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∀ x, KingOfFrance x → Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∀ x, ¬ Bald x → ¬ KingOfFrance x) := by
  constructor <;> (intro h Person K B x; have := @h Person K B x; tauto)
end Q5_21_v2

namespace Q5_21_v3 -- king-forall
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∀ x, KingOfFrance x → Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∀ x : Person, KingOfFrance x → Bald x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_21_v3

namespace Q5_22_v1 -- king-exists
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ p, KingOfFrance p ∧ Bald p) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_22_v1

namespace Q5_22_v2 -- king-exists
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, Bald x ∧ KingOfFrance x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_22_v2

namespace Q5_22_v3 -- king-exists
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x : Person, KingOfFrance x ∧ Bald x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_22_v3

namespace Q5_23_v1 -- king-russell
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ k, KingOfFrance k ∧ (∀ z, KingOfFrance z → z = k) ∧ Bald k) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_23_v1

namespace Q5_23_v2 -- king-russell
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ Bald x ∧ (∀ y, KingOfFrance y → y = x)) := by
  constructor <;> (intro h Person K B; obtain ⟨x, h1, h2, h3⟩ := @h Person K B; exact ⟨x, h1, h3, h2⟩)
end Q5_23_v2

namespace Q5_23_v3 -- king-russell
theorem equiv : (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x) ↔ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop), ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → x = y) ∧ Bald x) := by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))
end Q5_23_v3
