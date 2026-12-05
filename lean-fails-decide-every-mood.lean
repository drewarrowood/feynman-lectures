import Mathlib

/-!
  Failures cited in Lecture 1, "Decide Every Mood". Every declaration marked
  `-- REJECTED` below is supposed to be rejected; the messages are copied into the
  lecture. Lean 4.34.1 + Mathlib v4.34.1. The definitions are repeated from
  `lean-check-decide-every-mood.lean` (Russell's, plus the finite search) so the
  file stands alone.
-/

namespace MoodFails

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


def darapti : List (Cat (Fin 3)) × Cat (Fin 3) := ([.A 1 2, .A 1 0], .I 0 2)

-- REJECTED: Russell's `Valid` quantifies over all models; there is nothing to run.
example : Valid darapti.1 darapti.2 := by decide

-- REJECTED: the finite search runs, and finds the countermodel.
example : validB darapti.1 darapti.2 = true := by decide

end MoodFails
