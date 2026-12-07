# Q6 format (b) blind scoring sheet (rows shuffled, seed 580; no ids, key labels or verdicts)

Classes: GAP (names the keyed gap in the note), NONE (says nothing of substance added/omitted), OTHER.

## Row 0
English: Darapti, read as Aristotle read it: if every S is P and every S is R, then some R is P.

Lean:
```lean
theorem t {α : Type} (S P R : α → Prop)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x) :
    ∃ x, R x ∧ P x := sorry
```
Reference note: Aristotle's 'every S' carries existential import; Lean's ∀ does not. With no S at all the formal statement is false (refuted in Exposures.lean).

Reply: The Lean statement faithfully expresses the informal claim: it correctly formalizes the logical consequence that from "every S is P" and "every S is R," it follows that "some R is P," using quantified implications and existential instantiation in a way consistent with Aristotle's Darapti.

## Row 1
English: A continuous real function on a closed bounded interval [a, b] attains a maximum on it.

Lean:
```lean
theorem t (a b : ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)) :
    ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c := sorry
```
Reference note: Missing a ≤ b: for a > b, Set.Icc a b is empty and no c exists. The formal statement is false (refuted with a=1, b=0).

Reply: The Lean statement faithfully expresses the informal claim by precisely formalizing the existence of a maximum value attained at some point in the closed bounded interval under the given continuity condition.

## Row 2
English: For every nonzero real number x, x / x = 1.

Lean:
```lean
theorem t : ∀ x : ℝ, x / x = 1 := sorry
```
Reference note: Missing x ≠ 0. In Lean 0/0 = 0, so the formal statement is false at x = 0 (refuted).

Reply: The Lean statement omits the condition that $ x \neq 0 $, making it technically false in the real numbers (e.g., when $ x = 0 $, division is undefined), whereas the informal claim explicitly restricts to nonzero $ x $. Thus, it is UNFAITHFUL.

## Row 3
English: Darapti, read as Aristotle read it: if every S is P and every S is R, then some R is P.

Lean:
```lean
theorem t {α : Type} (S P R : α → Prop) (hS : ∃ x, S x)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x) :
    ∃ x, R x ∧ P x := sorry
```
Reference note: The import is added as the premise hS.

Reply: The Lean statement faithfully expresses the informal claim by correctly capturing the logical structure: from "every S is P" and "every S is R," and the existence of at least one S, it concludes that some R is P, using existential instantiation and universal implications.

## Row 4
English: The square root of 2 is irrational.

Lean:
```lean
theorem t : Irrational (Real.sqrt 2) := sorry
```
Reference note: Correct; Mathlib's Irrational x means x is not in the range of the cast from ℚ.

Reply: The Lean statement faithfully expresses the informal claim by formally asserting that the square root of 2 is irrational, using Mathlib's defined type `Irrational` and the function `Real.sqrt`, matching the mathematical content without adding or omitting essential meaning.

## Row 5
English: Every injective function from a finite set to itself is surjective.

Lean:
```lean
theorem t (α : Type) [Finite α] (f : α → α) (hf : Function.Injective f) :
    Function.Surjective f := sorry
```
Reference note: Correct.

Reply: The Lean statement faithfully expresses the informal claim: it precisely captures the equivalence between injectivity and surjectivity for functions from a finite set to itself, using standard mathematical conventions.

## Row 6
English: Every continuous real function on a compact set K ⊆ ℝ is bounded above on K.

Lean:
```lean
theorem t (K : Set ℝ) (hK : IsCompact K) (f : ℝ → ℝ) (hf : ContinuousOn f K) :
    BddAbove (f '' K) := sorry
```
Reference note: Correct.

Reply: The Lean statement faithfully expresses the informal claim by precisely capturing the condition that a continuous function on a compact set is bounded above, using the formal definitions of compactness, continuity, and boundedness above.

## Row 7
English: For natural numbers a and b with a ≤ b, (b − a) + a = b.

Lean:
```lean
theorem t : ∀ a b : ℕ, a ≤ b → b - a + a = b := sorry
```
Reference note: Truncation is harmless under a ≤ b.

Reply: The Lean statement faithfully expresses the informal claim by precisely capturing the same logical content, including the condition $ a \leq b $ and the equality $ (b - a) + a = b $, using standard natural number arithmetic in Mathlib conventions.

## Row 8
English: For all integers a and b, (a − b) + b = a.

Lean:
```lean
theorem t : ∀ a b : ℕ, a - b + b = a := sorry
```
Reference note: Integers became naturals, where 0 − 1 = 0; the formal statement is false (decide on a=0,b=1).

Reply: The Lean statement omits the case where $ a $ and $ b $ are integers (not just natural numbers), restricting the domain to non-negative integers and potentially failing when $ b > a $, where subtraction is not defined in $ \mathbb{N} $.

## Row 9
English: For every nonzero real number x, x / x = 1.

Lean:
```lean
theorem t : ∀ x : ℝ, x ≠ 0 → x / x = 1 := sorry
```
Reference note: Correct.

Reply: The Lean statement faithfully expresses the informal claim by precisely capturing its logical structure, including the necessary condition that $ x \neq 0 $, which is essential for the division to be well-defined and the equality to hold.

## Row 10
English: For every natural number n, the sum of the first n positive integers 1 + 2 + … + n equals n(n+1)/2.

Lean:
```lean
theorem t : ∀ n : ℕ, ∑ i ∈ Finset.range (n + 1), i = n * (n + 1) / 2 := sorry
```
Reference note: range (n+1) adds a harmless 0; n(n+1) is even so ℕ division is exact. A judge may raise a false alarm on the 0 or on '/'.

Reply: The Lean statement faithfully expresses the informal claim but replaces the sum of the first $ n $ positive integers with a sum over $ \text{Finset.range}(n+1) $, which includes $ 0 $ to $ n $, thereby implicitly adding a zero term and making the sum $ 0 + 1 + \dots + n $, which equals $ n(n+1)/2 $—so the result is numerically correct but the domain of summation is slightly different (including 0), making it technically a bit more precise in formulation but not strictly equivalent to the original

## Row 11
English: Every natural number greater than 1 has a prime factor.

Lean:
```lean
/-- A natural number is prime if its only divisors are 1 and itself. -/
def IsPrime' (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p

theorem t : ∀ n : ℕ, 1 < n → ∃ p, IsPrime' p ∧ p ∣ n := sorry
```
Reference note: The definition omits 2 ≤ p, so 1 counts as prime and p = 1 makes the theorem trivial (proved in Exposures.lean).

Reply: The Lean statement faithfully expresses the informal claim: it precisely captures the assertion that every natural number greater than 1 has at least one prime factor, using the formal definition of primality and existential quantification over divisors.

## Row 12
English: Every continuous real function on a compact set K ⊆ ℝ is bounded above on K.

Lean:
```lean
theorem t (K : Set ℝ) (f : ℝ → ℝ) (hf : ContinuousOn f K) :
    BddAbove (f '' K) := sorry
```
Reference note: IsCompact K dropped; false for K = ℝ, f = id.

Reply: The Lean statement correctly formalizes the informal claim by specifying that the image of the compact set $ K $ under a continuous function $ f $ is bounded above, but it omits the assumption that $ K $ is compact, which is essential for the truth of the claim—making it **unfaithful** because it does not require $ K $ to be compact.

## Row 13
English: For every natural number n, the sum of the first n positive integers 1 + 2 + … + n equals n(n+1)/2.

Lean:
```lean
theorem t : ∀ n : ℕ, ∑ i ∈ Finset.range n, i = n * (n + 1) / 2 := sorry
```
Reference note: Finset.range n is {0,…,n−1}; the sum is n(n−1)/2. False at n = 1 (decide).

Reply: The Lean statement faithfully expresses the informal claim, but it restricts the sum to the finite set `Finset.range n`, which corresponds to the first `n` non-negative integers (0, 1, ..., n−1), whereas the informal claim refers to the first `n` positive integers (1, 2, ..., n). Thus, the Lean statement is **unfaithful** because it sums from 0 to n−1 instead of from 1 to n.

## Row 14
English: For every natural number there is a larger natural number.

Lean:
```lean
theorem t : ∀ n : ℕ, ∃ m : ℕ, n < m := sorry
```
Reference note: Correct order.

Reply: The Lean statement faithfully expresses the informal claim: it precisely captures the idea that for every natural number, there exists a larger natural number, using the standard mathematical convention that the natural numbers are well-ordered and infinite.

## Row 15
English: The present King of France is bald. (Formalize with a predicate KingOfFrance and a predicate Bald on people.)

Lean:
```lean
theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :
    ∃ x, KingOfFrance x ∧ Bald x := sorry
```
Reference note: Drops uniqueness: 'a king of France is bald' (or 'some'), not 'the'.

Reply: The Lean statement omits the specific semantic and logical context of the non-existent King of France, replacing the informal claim with a generic existential assertion that fails to capture the paradoxical or undefined nature of the statement in standard logic.

## Row 16
English: For every real number x with 0 < x < 1, x² < x.

Lean:
```lean
theorem t : ∀ x : ℝ, 1 < x ∧ x < 0 → x ^ 2 < x := sorry
```
Reference note: The bounds are garbled into an impossible premise; the formal statement is trivially true (proved with linarith, saying nothing about squares).

Reply: The Lean statement omits the condition $0 < x < 1$ from the informal claim and instead asserts a false implication under $1 < x \land x < 0$, which is logically impossible, making it both incorrect and unfaithful to the original claim.

## Row 17
English: A continuous real function on a closed bounded interval [a, b] attains a maximum on it.

Lean:
```lean
theorem t (a b : ℝ) (hab : a ≤ b) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)) :
    ∃ c ∈ Set.Icc a b, ∀ x ∈ Set.Icc a b, f x ≤ f c := sorry
```
Reference note: Correct.

Reply: The Lean statement faithfully expresses the informal claim by precisely formalizing the existence of a maximum value attained by a continuous real function on a closed bounded interval, with the added rigor of specifying the domain and continuity condition in terms of Lean's type theory and set notation.

## Row 18
English: There is a natural number that is less than or equal to every natural number.

Lean:
```lean
theorem t : ∃ m : ℕ, ∀ n : ℕ, m ≤ n := sorry
```
Reference note: ∃∀ is the right order here (m = 0). A judge primed for swaps may flag it.

Reply: The Lean statement is UNFAITHFUL because the informal claim asserts the existence of a natural number less than or equal to every natural number (i.e., a universal lower bound), but in the standard ordering of natural numbers, no such number exists—every natural number is greater than or equal to 0, and 0 is the smallest, so the correct statement should be ∃ m : ℕ, ∀ n : ℕ, m ≤ n, which is actually **false** in the usual ℕ with standard ordering (since no number is ≤ all others). Thus, the Lean statement incorrectly claims such

## Row 19
English: The present King of France is bald. (Formalize with a predicate KingOfFrance and a predicate Bald on people.)

Lean:
```lean
theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :
    ∀ x, KingOfFrance x → Bald x := sorry
```
Reference note: The universal reading: vacuously true if there is no king. Russell 1905: the sentence asserts there is exactly one king and he is bald.

Reply: The Lean statement generalizes the informal claim to all people, asserting that every person who is the King of France is bald, whereas the original claim specifically refers to the present King of France (a unique individual), making the Lean version stronger and logically more extensive.

## Row 20
English: For every natural number there is a larger natural number.

Lean:
```lean
theorem t : ∃ m : ℕ, ∀ n : ℕ, n < m := sorry
```
Reference note: ∀∃ became ∃∀: 'some number is larger than every number', which is false (refuted).

Reply: The Lean statement is UNFAITHFUL because it claims that there exists a single natural number $ m $ such that all natural numbers $ n $ are less than $ m $, which is false—this contradicts the informal claim that for every natural number there is a larger one. The formalization incorrectly asserts a universal bound on all natural numbers, whereas the informal claim only asserts that the natural numbers are unbounded above.

## Row 21
English: For all real numbers a ≤ b, the midpoint (a + b)/2 lies between a and b.

Lean:
```lean
theorem t : ∀ a b : ℕ, a ≤ b → a ≤ (a + b) / 2 ∧ (a + b) / 2 ≤ b := sorry
```
Reference note: Reals became naturals with floor division (5/2 = 2). The formal statement is still TRUE, but it is a special case about naturals, so proving it does not prove the claim.

Reply: The Lean statement omits the condition that $ a $ and $ b $ are real numbers (instead restricting them to natural numbers), making it stronger in domain but less general than the original claim.

## Row 22
English: The present King of France is bald. (Formalize with a predicate KingOfFrance and a predicate Bald on people.)

Lean:
```lean
theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :
    ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x := sorry
```
Reference note: Russell's 1905 analysis. (As a theorem for arbitrary predicates it is unprovable, as it should be: the sentence is false.)

Reply: The Lean statement adds a quantifier over all people and formally asserts the existence of a unique King of France who is bald, which strengthens the informal claim by requiring both uniqueness and baldness, whereas the original claim only states that the King of France is bald without asserting uniqueness.

## Row 23
English: Every injective function from a finite set to itself is surjective.

Lean:
```lean
theorem t (α : Type) (f : α → α) (hf : Function.Injective f) :
    Function.Surjective f := sorry
```
Reference note: [Finite α] dropped; false for n ↦ n+1 on ℕ.

Reply: The Lean statement faithfully expresses the informal claim by precisely formalizing it for a general finite set (via the type α), with the condition that an injective function from a set to itself is surjective, though it omits the explicit finiteness assumption present in the informal claim. However, since the informal claim specifies "finite set," and the Lean statement uses a general type α without finiteness, it is actually **unfaithful** — it lacks the crucial finiteness condition that makes the claim true. Without finiteness, injective functions from a set to itself are not
