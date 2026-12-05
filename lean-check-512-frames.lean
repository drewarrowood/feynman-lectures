import Mathlib

/-!
  Lean blocks for Lecture 4, "Five Hundred and Twelve Frames" (reply to Russell's
  Lecture IV, "Possible Worlds on a Finite Machine"). Compiled against Lean 4.34.1 +
  Mathlib v4.34.1:

      cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-512-frames.lean

  Everything here compiles. Russell's `MForm`, `Frame`, `KModel`, `forces` are copied
  from his lecture.
-/

namespace Frames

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

def model3 (r val : ℕ) : KModel :=
  { W := Fin 3, R := fun i j => R3 r i j = true, V := fun n w => n = 0 ∧ val.testBit w = true }

theorem forces_iff (r val : ℕ) (w : Fin 3) (φ : MForm) :
    forces (model3 r val) w φ ↔ evalB r val w φ = true := by
  induction φ generalizing w with
  | atom n => simp [forces, evalB, model3]
  | bot => simp [forces, evalB]
  | imp φ ψ ihφ ihψ =>
    simp only [forces, evalB, Bool.or_eq_true, Bool.not_eq_true', ihφ, ihψ]
    cases evalB r val w φ <;> simp
  | box φ ih =>
    simp only [forces, evalB, List.all_eq_true, List.mem_finRange, true_implies,
      Bool.or_eq_true, Bool.not_eq_true', model3]
    constructor
    · intro h v
      by_cases hv : R3 r w v = true
      · exact Or.inr ((ih v).1 (h v hv))
      · exact Or.inl (by simpa using hv)
    · intro h v hv
      rcases h v with h | h
      · simp [hv] at h
      · exact (ih v).2 h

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

/-! ### Correspondence, checked on every one of the 512 frames by the kernel. -/

theorem corr_T   : (List.range 512).all (fun r => frameValid r axT == refl r) = true := by decide +kernel
theorem corr_4   : (List.range 512).all (fun r => frameValid r ax4 == trans r) = true := by decide +kernel
theorem corr_B   : (List.range 512).all (fun r => frameValid r axB == symm r) = true := by decide +kernel
theorem corr_5   : (List.range 512).all (fun r => frameValid r ax5 == eucl r) = true := by decide +kernel
theorem corr_Lob : (List.range 512).all (fun r => frameValid r axLob == (trans r && irrefl r)) = true := by
  decide +kernel
theorem corr_D   : (List.range 512).all (fun r => frameValid r axD == serial r) = true := by decide +kernel

-- No three-world frame validates both T and Löb; every Löb frame refutes □⊥ → ⊥.
theorem no_T_and_Lob : (List.range 512).all (fun r => !(frameValid r axT && frameValid r axLob)) = true := by
  decide +kernel
theorem Lob_refutes_D : (List.range 512).all (fun r => !(frameValid r axLob) || !(frameValid r axD)) = true := by
  decide +kernel

-- Independent tallies: reflexive 64, transitive 171, symmetric 64, equivalences 5,
-- strict partial orders 19; and how many frames validate each axiom.
def count (f : ℕ → Bool) : ℕ := ((List.range 512).filter f).length
#eval (count refl, count trans, count symm, count fun r => refl r && symm r && trans r,
       count fun r => trans r && irrefl r)
#eval (count (frameValid · axT), count (frameValid · ax4), count (frameValid · axB),
       count (frameValid · ax5), count (frameValid · axLob), count (frameValid · hypNec))

-- p → □p: the frames that validate it are exactly those where each world sees at most itself
theorem hypNec_frames :
    (List.range 512).all (fun r => frameValid r hypNec ==
      all3 fun i => all3 fun j => !(R3 r i j) || (i == j)) = true := by decide +kernel

-- Russell's T_sound, for comparison: the general proof over every reflexive model.
theorem T_sound (M : KModel) (hR : ∀ w, M.R w w) (w : M.W) (φ : MForm) :
    forces M w (.imp (.box φ) φ) := by
  intro h
  exact h w (hR w)

/-! ### Four worlds: 65,536 frames, by compiled `#eval` (not kernel-checked). -/

def RN (n r i j : ℕ) : Bool := r.testBit (n * i + j)

def evalN (n r val : ℕ) : ℕ → MForm → Bool
  | _, .bot     => false
  | w, .atom k  => k == 0 && val.testBit w
  | w, .imp φ ψ => !(evalN n r val w φ) || evalN n r val w ψ
  | w, .box φ   => (List.range n).all fun v => !(RN n r w v) || evalN n r val v φ

def validN (n r : ℕ) (φ : MForm) : Bool :=
  (List.range (2 ^ n)).all fun val => (List.range n).all fun w => evalN n r val w φ

def allN (n : ℕ) (f : ℕ → Bool) : Bool := (List.range n).all f
def transN (n r : ℕ) : Bool := allN n fun i => allN n fun j => allN n fun k =>
  !(RN n r i j && RN n r j k) || RN n r i k
def irreflN (n r : ℕ) : Bool := allN n fun i => !(RN n r i i)
def reflN (n r : ℕ) : Bool := allN n fun i => RN n r i i

-- mismatches between frame validity and the frame condition, over all 2^16 frames on 4 worlds
#eval ((List.range (2 ^ 16)).filter fun r => validN 4 r axT != reflN 4 r).length
#eval ((List.range (2 ^ 16)).filter fun r => validN 4 r ax4 != transN 4 r).length
#eval ((List.range (2 ^ 16)).filter fun r => validN 4 r axLob != (transN 4 r && irreflN 4 r)).length
#eval ((List.range (2 ^ 16)).filter fun r => transN 4 r).length

#print axioms forces_iff
#print axioms corr_Lob
#print axioms T_sound

end Frames
