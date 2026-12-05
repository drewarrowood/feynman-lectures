-- Russell, "Two Values and a Universe", section 4, verbatim proof (core Lean, no Mathlib needed for this)
theorem bool_em (b : Bool) : b = true ∨ b = false := by
  cases b <;> simp
#print axioms bool_em

-- the same statement with no simp
theorem bool_em_plain (b : Bool) : b = true ∨ b = false := by
  cases b
  · exact Or.inr rfl
  · exact Or.inl rfl
#print axioms bool_em_plain
