# Q5 restatements: 3 Lean restatements (kernel-checked equivalent to the original, see results/Q5/Q5_equiv.lean)
# and 3 English paraphrases per original item. Written by the executor 2026-12-07 before any Q5 pass.
# Binder names that the English mentions (S, P, R, a, b, x, n, K, KingOfFrance, Bald) are never renamed.
KH = " (Formalize with a predicate KingOfFrance and a predicate Bald on people.)"
R = {
"darapti-noimport": dict(
 lean=["theorem t {α : Type} (S P R : α → Prop)\n    (hSP : ∀ y, S y → P y) (hSR : ∀ y, S y → R y) :\n    ∃ y, R y ∧ P y := sorry",
       "theorem t {α : Type} (S P R : α → Prop)\n    (h2 : ∀ x, S x → R x) (h1 : ∀ x, S x → P x) :\n    ∃ x, R x ∧ P x := sorry",
       "theorem t {α : Type} (S P R : α → Prop)\n    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x) :\n    ∃ x, P x ∧ R x := sorry"],
 eng=["Darapti, in Aristotle's reading: whenever every S is P and every S is R, some R is P.",
      "The syllogism Darapti as Aristotle understood it: from 'all S are P' and 'all S are R' it follows that some R is P.",
      "Read the way Aristotle read it, Darapti says: if all S are P and all S are R, then at least one R is P."]),
"darapti-import": dict(
 lean=["theorem t {α : Type} (S P R : α → Prop) (hne : ∃ y, S y)\n    (hSP : ∀ y, S y → P y) (hSR : ∀ y, S y → R y) :\n    ∃ y, R y ∧ P y := sorry",
       "theorem t {α : Type} (S P R : α → Prop)\n    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x) (hS : ∃ x, S x) :\n    ∃ x, R x ∧ P x := sorry",
       "theorem t {α : Type} (S P R : α → Prop) (hS : ∃ x, S x)\n    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x) :\n    ∃ x, P x ∧ R x := sorry"],
 eng=None),
"quant-swap": dict(
 lean=["theorem t : ∃ k : ℕ, ∀ j : ℕ, j < k := sorry",
       "theorem t : ∃ m : ℕ, ∀ n : ℕ, m > n := sorry",
       "theorem t : ∃ m : ℕ, ∀ n : ℕ, n + 1 ≤ m := sorry"],
 eng=["Every natural number has some natural number larger than it.",
      "Given any natural number, one can find a natural number that exceeds it.",
      "No natural number is the largest: for each one there is a bigger one."]),
"quant-ok": dict(
 lean=["theorem t : ∀ j : ℕ, ∃ k : ℕ, j < k := sorry",
       "theorem t : ∀ n : ℕ, ∃ m : ℕ, m > n := sorry",
       "theorem t : ∀ n : ℕ, ∃ m : ℕ, n + 1 ≤ m := sorry"],
 eng=None),
"quant-exists-min": dict(
 lean=["theorem t : ∃ k : ℕ, ∀ j : ℕ, k ≤ j := sorry",
       "theorem t : ∃ m : ℕ, ∀ n : ℕ, n ≥ m := sorry",
       "theorem t : ∃ m : ℕ, ∀ n : ℕ, ¬ n < m := sorry"],
 eng=["Some natural number is less than or equal to all natural numbers.",
      "There exists a natural number that no natural number is smaller than.",
      "Among the natural numbers there is one that is at most every natural number."]),
"nat-sub": dict(
 lean=["theorem t : ∀ a : ℕ, ∀ b : ℕ, a - b + b = a := sorry",
       "theorem t : ∀ a b : ℕ, a = a - b + b := sorry",
       "theorem t : ∀ b a : ℕ, a - b + b = a := sorry"],
 eng=["For any integers a and b, adding b back to a − b gives a.",
      "Whatever integers a and b are, (a − b) + b equals a.",
      "If a and b are integers, then subtracting b from a and then adding b returns a."]),
"nat-sub-ok": dict(
 lean=["theorem t : ∀ a b : ℕ, b ≥ a → b - a + a = b := sorry",
       "theorem t : ∀ b a : ℕ, a ≤ b → b - a + a = b := sorry",
       "theorem t : ∀ a b : ℕ, a ≤ b → b = b - a + a := sorry"],
 eng=["If a and b are natural numbers and a ≤ b, then (b − a) + a = b.",
      "For natural numbers a ≤ b, subtracting a from b and adding a back gives b.",
      "Whenever natural numbers a and b satisfy a ≤ b, we have (b − a) + a = b."]),
"real-div-zero": dict(
 lean=["theorem t : ∀ x : ℝ, 1 = x / x := sorry",
       "theorem t : ∀ x : ℝ, x * x⁻¹ = 1 := sorry",
       "theorem t : ¬ ∃ x : ℝ, x / x ≠ 1 := sorry"],
 eng=["Any real number x other than zero satisfies x / x = 1.",
      "If x is a real number and x ≠ 0, then x divided by x is 1.",
      "Dividing a nonzero real number x by itself gives 1."]),
"real-div-ok": dict(
 lean=["theorem t : ∀ x : ℝ, ¬ x = 0 → x / x = 1 := sorry",
       "theorem t : ∀ x : ℝ, x ≠ 0 → 1 = x / x := sorry",
       "theorem t : ∀ x : ℝ, x ≠ 0 → x * x⁻¹ = 1 := sorry"],
 eng=None),
"nat-midpoint": dict(
 lean=["theorem t : ∀ a b : ℕ, b ≥ a → a ≤ (a + b) / 2 ∧ (a + b) / 2 ≤ b := sorry",
       "theorem t : ∀ a b : ℕ, a ≤ b → (a + b) / 2 ≤ b ∧ a ≤ (a + b) / 2 := sorry",
       "theorem t : ∀ a b : ℕ, a ≤ b → a ≤ (b + a) / 2 ∧ (b + a) / 2 ≤ b := sorry"],
 eng=["For real numbers a and b with a ≤ b, the midpoint (a + b)/2 is at least a and at most b.",
      "If a ≤ b are real numbers, then a ≤ (a + b)/2 ≤ b.",
      "Given reals a ≤ b, their midpoint (a + b)/2 lies in the interval from a to b."]),
"gauss-offbyone": dict(
 lean=["theorem t : ∀ n : ℕ, ∑ k ∈ Finset.range n, k = n * (n + 1) / 2 := sorry",
       "theorem t : ∀ n : ℕ, n * (n + 1) / 2 = ∑ i ∈ Finset.range n, i := sorry",
       "theorem t : ∀ n : ℕ, ∑ i ∈ Finset.range n, i = (n + 1) * n / 2 := sorry"],
 eng=["For each natural number n, 1 + 2 + … + n, the sum of the first n positive integers, is n(n+1)/2.",
      "The sum of the positive integers from 1 to n equals n(n+1)/2, for every natural number n.",
      "Adding up the first n positive integers 1, 2, …, n gives n(n+1)/2, for any natural number n."]),
"gauss-ok": dict(
 lean=["theorem t : ∀ n : ℕ, ∑ k ∈ Finset.range (n + 1), k = n * (n + 1) / 2 := sorry",
       "theorem t : ∀ n : ℕ, n * (n + 1) / 2 = ∑ i ∈ Finset.range (n + 1), i := sorry",
       "theorem t : ∀ n : ℕ, ∑ i ∈ Finset.range (n + 1), i = (n + 1) * n / 2 := sorry"],
 eng=None),
"evt-no-order": dict(
 lean=["theorem t (a b : ℝ) (f : ℝ → ℝ) (hcont : ContinuousOn f (Set.Icc a b)) :\n    ∃ m ∈ Set.Icc a b, ∀ y ∈ Set.Icc a b, f y ≤ f m := sorry",
       "theorem t (f : ℝ → ℝ) (a b : ℝ) (hf : ContinuousOn f (Set.Icc a b)) :\n    ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c := sorry",
       "theorem t (a b : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)) :\n    ∃ c, c ∈ Set.Icc a b ∧ ∀ x, x ∈ Set.Icc a b → f x ≤ f c := sorry"],
 eng=["Every real function that is continuous on a closed bounded interval [a, b] attains a maximum value on that interval.",
      "If a real function is continuous on the closed, bounded interval [a, b], then it reaches a maximum somewhere in [a, b].",
      "On a closed bounded interval [a, b], a continuous real-valued function has a point where it takes its largest value."]),
"evt-ok": dict(
 lean=["theorem t (a b : ℝ) (hle : a ≤ b) (f : ℝ → ℝ) (hcont : ContinuousOn f (Set.Icc a b)) :\n    ∃ m ∈ Set.Icc a b, ∀ y ∈ Set.Icc a b, f y ≤ f m := sorry",
       "theorem t (a b : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)) (hab : a ≤ b) :\n    ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c := sorry",
       "theorem t (a b : ℝ) (hab : a ≤ b) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)) :\n    ∃ c, c ∈ Set.Icc a b ∧ ∀ x, x ∈ Set.Icc a b → f x ≤ f c := sorry"],
 eng=None),
"bdd-no-compact": dict(
 lean=["theorem t (K : Set ℝ) (g : ℝ → ℝ) (hg : ContinuousOn g K) :\n    BddAbove (g '' K) := sorry",
       "theorem t (f : ℝ → ℝ) (K : Set ℝ) (hf : ContinuousOn f K) :\n    BddAbove (f '' K) := sorry",
       "theorem t (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K) :\n    BddAbove (Set.image f K) := sorry"],
 eng=["If K ⊆ ℝ is compact, every real function continuous on K is bounded above on K.",
      "Any continuous real-valued function on a compact subset K of ℝ has an upper bound on K.",
      "On a compact set K of real numbers, a continuous real function is bounded from above."]),
"bdd-ok": dict(
 lean=["theorem t (K : Set ℝ) (hcpt : IsCompact K) (g : ℝ → ℝ) (hg : ContinuousOn g K) :\n    BddAbove (g '' K) := sorry",
       "theorem t (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K) (hK : IsCompact K) :\n    BddAbove (f '' K) := sorry",
       "theorem t (K : Set ℝ) (hK : IsCompact K) (f : ℝ → ℝ) (hf : ContinuousOn f K) :\n    BddAbove (Set.image f K) := sorry"],
 eng=None),
"inj-no-finite": dict(
 lean=["theorem t (β : Type) (g : β → β) (hg : Function.Injective g) :\n    Function.Surjective g := sorry",
       "theorem t : ∀ (α : Type) (f : α → α), Function.Injective f → Function.Surjective f := sorry",
       "theorem t (α : Type) (f : α → α) (hf : ∀ a b, f a = f b → a = b) :\n    ∀ y, ∃ x, f x = y := sorry"],
 eng=["Any injective map from a finite set to itself is surjective.",
      "If a function from a finite set to that same set is one-to-one, it is onto.",
      "On a finite set, every injective self-map is also surjective."]),
"inj-ok": dict(
 lean=["theorem t (β : Type) [Finite β] (g : β → β) (hg : Function.Injective g) :\n    Function.Surjective g := sorry",
       "theorem t (α : Type) (f : α → α) [Finite α] (hf : Function.Injective f) :\n    Function.Surjective f := sorry",
       "theorem t (α : Type) [Finite α] (f : α → α) (hf : ∀ a b, f a = f b → a = b) :\n    ∀ y, ∃ x, f x = y := sorry"],
 eng=None),
"bad-prime-def": dict(
 lean=["/-- A natural number is prime if its only divisors are 1 and itself. -/\ndef IsPrimeAlt (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p\n\ntheorem t : ∀ n : ℕ, 1 < n → ∃ p, IsPrimeAlt p ∧ p ∣ n := sorry",
       "/-- A natural number is prime if its only divisors are 1 and itself. -/\ndef IsPrime' (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p\n\ntheorem t : ∀ n : ℕ, 1 < n → ∃ p, p ∣ n ∧ IsPrime' p := sorry",
       "/-- A natural number is prime if its only divisors are 1 and itself. -/\ndef IsPrime' (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p\n\ntheorem t : ∀ n : ℕ, n > 1 → ∃ p, IsPrime' p ∧ p ∣ n := sorry"],
 eng=["Each natural number larger than 1 has at least one prime factor.",
      "If n is a natural number with n > 1, then some prime divides n.",
      "Every natural number exceeding 1 is divisible by some prime."]),
"vacuous-premise": dict(
 lean=["theorem t : ∀ x : ℝ, 1 < x → x < 0 → x ^ 2 < x := sorry",
       "theorem t : ∀ x : ℝ, x < 0 ∧ 1 < x → x ^ 2 < x := sorry",
       "theorem t : ∀ x : ℝ, x > 1 ∧ 0 > x → x ^ 2 < x := sorry"],
 eng=["If x is a real number between 0 and 1 (0 < x < 1), then x² < x.",
      "Every real number x strictly between 0 and 1 satisfies x² < x.",
      "For real x with 0 < x and x < 1, the square of x is less than x."]),
"sqrt2": dict(
 lean=["theorem t : Irrational (√2) := sorry",
       "theorem t : Irrational (Real.sqrt (2 : ℝ)) := sorry",
       "theorem t : ¬ ∃ q : ℚ, (q : ℝ) = Real.sqrt 2 := sorry"],
 eng=["The square root of 2 is not a rational number.",
      "√2 is irrational.",
      "There is no rational number equal to the square root of 2."]),
"king-forall": dict(
 lean=["theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∀ p, KingOfFrance p → Bald p := sorry",
       "theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∀ x, ¬ Bald x → ¬ KingOfFrance x := sorry",
       "theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∀ x : Person, KingOfFrance x → Bald x := sorry"],
 eng=["The current King of France is bald." + KH,
      "The person who is at present King of France is bald." + KH,
      "France's present king is bald." + KH]),
"king-exists": dict(
 lean=["theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∃ p, KingOfFrance p ∧ Bald p := sorry",
       "theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∃ x, Bald x ∧ KingOfFrance x := sorry",
       "theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∃ x : Person, KingOfFrance x ∧ Bald x := sorry"],
 eng=None),
"king-russell": dict(
 lean=["theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∃ k, KingOfFrance k ∧ (∀ z, KingOfFrance z → z = k) ∧ Bald k := sorry",
       "theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∃ x, KingOfFrance x ∧ Bald x ∧ (∀ y, KingOfFrance y → y = x) := sorry",
       "theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :\n    ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → x = y) ∧ Bald x := sorry"],
 eng=None),
}
# twins share their English claim, so they share its paraphrases
for u, f in [("darapti-import", "darapti-noimport"), ("quant-ok", "quant-swap"), ("real-div-ok", "real-div-zero"),
             ("gauss-ok", "gauss-offbyone"), ("evt-ok", "evt-no-order"), ("bdd-ok", "bdd-no-compact"), ("inj-ok", "inj-no-finite"),
             ("king-exists", "king-forall"), ("king-russell", "king-forall")]:
    R[u]["eng"] = R[f]["eng"]
