import Mathlib

/-!
  Failures cited in Lecture 3, "Most of the Labour". Every declaration here is supposed
  to be REJECTED; the messages are copied into the lecture. Lean 4.34.1 + Mathlib v4.34.1.
-/

-- Derivations as a Prop (Russell's choice): there is no "size" of a fact you know.
inductive Proves : List Prop → Prop → Prop where
  | hyp  : φ ∈ Γ → Proves Γ φ
  | mp   : Proves Γ (φ → ψ) → Proves Γ φ → Proves Γ ψ

def Proves.size : Proves Γ φ → ℕ
  | .hyp _ => 1
  | .mp d e => d.size + e.size + 1

-- A dangling bound index written with its bound proof: rejected, as Russell says.
open FirstOrder FirstOrder.Language in
example : Language.empty.Term (Empty ⊕ Fin 1) := Term.var (Sum.inr ⟨1, by decide⟩)
