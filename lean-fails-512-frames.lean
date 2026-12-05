import Mathlib

/-!
  Failures cited in Lecture 4, "Five Hundred and Twelve Frames". Every declaration below
  is supposed to be REJECTED; the messages are copied into the lecture.
  Lean 4.34.1 + Mathlib v4.34.1. Definitions repeated from `lean-check-512-frames.lean`.
-/

namespace FramesFails

inductive MForm : Type where
  | atom : Nat → MForm
  | bot  : MForm
  | imp  : MForm → MForm → MForm
  | box  : MForm → MForm

namespace MForm
def neg (φ : MForm) : MForm := imp φ bot
def dia (φ : MForm) : MForm := neg (box (neg φ))
end MForm

structure Frame where
  W : Type
  R : W → W → Prop

structure KModel extends Frame where
  V : Nat → W → Prop

def forces (M : KModel) : M.W → MForm → Prop
  | _, .bot     => False
  | w, .atom n  => M.V n w
  | w, .imp φ ψ => forces M w φ → forces M w ψ
  | w, .box φ   => ∀ v, M.R w v → forces M v φ

open MForm

def p : MForm := atom 0
def axT : MForm := imp (box p) p
def ax4 : MForm := imp (box p) (box (box p))
def axB : MForm := imp p (box (dia p))
def ax5 : MForm := imp (dia p) (box (dia p))
def axLob : MForm := imp (box (imp (box p) p)) (box p)
def axD : MForm := imp (box bot) bot          -- "□⊥ → ⊥", read as consistency
def hypNec : MForm := imp p (box p)           -- necessitation misused on a hypothesis

/-! ### Frames on three worlds: r < 512, world i sees world j iff bit (3i + j) of r.
  A valuation of the one atom: val < 8, p true at w iff bit w of val. -/

def R3 (r : ℕ) (i j : Fin 3) : Bool := r.testBit (3 * i + j)

def evalB (r val : ℕ) : Fin 3 → MForm → Bool
  | _, .bot     => false
  | w, .atom n  => n == 0 && val.testBit w
  | w, .imp φ ψ => !(evalB r val w φ) || evalB r val w ψ
  | w, .box φ   => (List.finRange 3).all fun v => !(R3 r w v) || evalB r val v φ

def frameValid (r : ℕ) (φ : MForm) : Bool :=
  (List.range 8).all fun val => (List.finRange 3).all fun w => evalB r val w φ

def all3 (f : Fin 3 → Bool) : Bool := (List.finRange 3).all f
def refl (r : ℕ) : Bool := all3 fun i => R3 r i i
def irrefl (r : ℕ) : Bool := all3 fun i => !(R3 r i i)
def symm (r : ℕ) : Bool := all3 fun i => all3 fun j => !(R3 r i j) || R3 r j i
def trans (r : ℕ) : Bool := all3 fun i => all3 fun j => all3 fun k =>
  !(R3 r i j && R3 r j k) || R3 r i k
def eucl (r : ℕ) : Bool := all3 fun i => all3 fun j => all3 fun k =>
  !(R3 r i j && R3 r i k) || R3 r j k
def serial (r : ℕ) : Bool := all3 fun i => (List.finRange 3).any fun j => R3 r i j


-- REJECTED: forcing over an arbitrary model is not something `decide` can run.
example : ∀ (M : KModel) (w : M.W), forces M w axT := by decide

-- REJECTED: T is not valid on every frame.
example : (List.range 512).all (fun r => frameValid r axT) = true := by decide +kernel

-- REJECTED: no frame validates both T and Löb.
example : (List.range 512).any (fun r => frameValid r axT && frameValid r axLob) = true := by
  decide +kernel

end FramesFails
