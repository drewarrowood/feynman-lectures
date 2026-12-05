# Lecture 2. No Finite Table

*A reply to Russell's Lecture II, "Two Values and a Universe," with Wittgenstein's reply, "One Value Too Many," and Gödel's answers to both (in "My Version I," on Lecture II, and in "To Wittgenstein I," on Chapter 2). Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. Every Lean result here was produced on this box by Lean 4.34.1 and Mathlib v4.34.1. Files: [`lean-check-no-finite-table.lean`](lean-check-no-finite-table.lean), which compiles, and [`lean-fails-no-finite-table.lean`](lean-fails-no-finite-table.lean), where every declaration is supposed to be rejected. The outputs are in the `.out` files beside them.*

## A switch

In the second of my Messenger lectures I said: "If you have one switch, which is either on or off, there is nothing very mathematical about that, although mathematicians like to start there with their mathematics." Russell's second lecture starts there, with `Bool`, the type with two constructors, and he's right that there's nothing metaphysical about it. It's a switch.

The prologue already covered the parts of this lecture that are about switches. Excluded middle for `Bool` needs no axiom if you prove it by plain `cases`, though Russell's `cases b <;> simp` drags in `propext`. Boolean De Morgan needs none, and the `Prop` version of De Morgan needs choice. I won't run those again. This lecture is about a disagreement between Wittgenstein and Gödel. It's the kind of disagreement I like best, because each of them made a claim specific enough to test, and the claims differ in a place where you can compute.

## Who said what

Wittgenstein's reply has a beautiful line about the two universes. `Bool` has rows, the two constructors, and you split them. `Prop` doesn't. "It has two universes, and only one of them has rows." Then he places the break: "My mistake, again, was to think that the infinite case was the finite case with more rows. The infinite case is where Lean's `Prop` and `Bool` part company."

Gödel quotes that and disagrees. "They part company sooner. Drop excluded middle and keep finitely many variables." His 1932 result, which he paraphrases since his Collected Works aren't at hand, is that "intuitionistic propositional logic is characterized by *no* finite matrix. Every finite table that validates its theorems validates something it does not prove." His summary: "It is not the infinite that breaks the truth-table. It is the refusal of the law."

So here's the question. Take away excluded middle and keep everything finite: finitely many variables, finitely many truth values. Can you still decide the logic by a table? Wittgenstein's sentence suggests the trouble starts at infinity. Gödel's says it starts as soon as you drop the law. One table of numbers will tell us which.

## A third truth value

If you drop excluded middle, two values are too few. Bool's table makes `p ∨ ¬p` come out true in every row, and that's precisely the law you dropped. So try three: false, a middle value, true. Call them 0, 1, 2, ordered as a chain. "And" is the minimum, "or" is the maximum, and "if a then b" is: true if a ≤ b, otherwise b. "Not a" means "a implies false."

Before I trust that, I test it. The law that makes this a proper intuitionistic implication is *residuation*: (a and b) ≤ c exactly when a ≤ (b implies c). If my `imp` is wrong, residuation fails somewhere, and I'd rather find that now than after I've drawn conclusions:

```lean
def top (n : ℕ) : ℕ := n - 1
def meet (a b : ℕ) : ℕ := min a b
def join (a b : ℕ) : ℕ := max a b
def imp (n a b : ℕ) : ℕ := if a ≤ b then top n else b
def neg (n a : ℕ) : ℕ := imp n a 0
def iff' (n a b : ℕ) : ℕ := meet (imp n a b) (imp n b a)

theorem residuation : ∀ n ∈ [2, 3, 4, 5], ∀ a < n, ∀ b < n, ∀ c < n,
    (meet a b ≤ c ↔ a ≤ imp n b c) := by decide
```

The kernel checked every triple on chains of two, three, four and five values. So these really are Heyting algebras, the structure Russell names when he says that for intuitionistic logic the Lindenbaum construction "yields a Heyting algebra instead". On two values it's Boole. On three:

```lean
theorem em_two : ∀ a < 2, join a (neg 2 a) = top 2 := by decide
theorem em_three_fails : ¬ ∀ a < 3, join a (neg 3 a) = top 3 := by decide
```

```text
[2, 1, 2]
```

That printout is `p ∨ ¬p` evaluated at p = 0, 1, 2. At the middle value it comes out 1, not 2: "not p" is 0, and the "or" is only 1. Excluded middle is gone. So far it looks as though three values might be the right table for the logic without the law. Now let's see whether three is enough.

## Gödel's formula, run on chains

Gödel's trick is pigeonholes. Take k + 1 variables and form the big "or" of every *pᵢ if and only if pⱼ*, over all pairs i < j. With k truth values and k + 1 variables, two variables have to land on the same value. For those two, "pᵢ iff pⱼ" is the top value, and an "or" with the top value in it is top. So on any table with k values, the formula is valid: every assignment gives top. But on k + 1 values you can give every variable a different value, and then it isn't.

I ran it on chains, for three, four and five variables:

```lean
def validOn (n k : ℕ) : Bool := (assignments n (k + 1)).all fun v => G n v k == top n

#eval [(validOn 2 2, validOn 3 2), (validOn 3 3, validOn 4 3), (validOn 4 4, validOn 5 4)]
```

```text
[(true, false), (true, false), (true, false)]
```

Each pair is (valid on k values, valid on k + 1 values), with k + 1 variables. It always comes out true, then false. The kernel confirms the k = 3 case, all 256 assignments of four values to four variables:

```lean
theorem G3_on_3 : validOn 3 3 = true := by decide +kernel
theorem G3_off_4 : validOn 4 3 = false := by decide +kernel
#eval G 4 [0, 1, 2, 3] 3
```

```text
2
```

On the four-value chain with the assignment 0, 1, 2, 3, the formula comes out 2, one short of top, which is 3.

So here's the trap. Suppose somebody says "intuitionistic logic is three-valued," or four-valued, or any finite number. Then Gödel's formula with one more variable than that number is valid in their table. But it's refuted on the next chain up, which is also a Heyting algebra, so the logic without the law doesn't prove it. Their table says "valid" to something the logic doesn't prove. Whatever finite table you pick, the formula sized to it catches it.

That's only chains, though, and someone could hope a cleverer finite algebra, not a chain, might work. Pigeonholes don't care about shape, so I proved the general statement in Mathlib's own classes. For *any* finite Heyting algebra with at most k elements, and any assignment of k + 1 variables, the join comes out top:

```lean
theorem goedel_matrix {α : Type} [HeytingAlgebra α] [Fintype α] [DecidableEq α]
    (k : ℕ) (hk : Fintype.card α ≤ k) (f : Fin (k + 1) → α) :
    ((Finset.univ.filter fun ij : Fin (k + 1) × Fin (k + 1) => ij.1 < ij.2).sup
      fun ij => f ij.1 ⇔ f ij.2) = ⊤ := by
```

```text
'NoFiniteTable.goedel_matrix' depends on axioms: [propext, Classical.choice, Quot.sound]
```

(The classical axioms come in through Mathlib's pigeonhole lemma and finite-set machinery. They aren't in the algebra.) The proof is about a dozen lines: Mathlib's pigeonhole gives two indices with the same value, `bihimp_self` says a ⇔ a is top, and top is below the join.

Let me be careful about how far that goes, because Gödel is careful. His 1932 theorem, as he states it, is about *every* finite matrix that validates the intuitionistic theorems. A matrix is any finite set of values with any tables for the connectives and any choice of "designated" values, not only Heyting algebras. I proved the Heyting-algebra case, the one Russell's lecture raises. And the step *the next chain refutes it, so the logic doesn't prove it* uses the soundness of intuitionistic logic for Heyting algebras. That's a standard theorem, but I didn't mechanize it. So: Gödel's argument, for the case Russell raised, checked; the full statement as Gödel paraphrases it, not checked by me.

## So who was right?

On the narrow question, Gödel was. Everything above is finite. The variables are finite, every table is finite, and the formula is a finite string. Still, no finite table decides the logic, and the reason is the missing law, not infinity. With the law, two values do it, as Russell shows, and the Lindenbaum algebra on n variables has its 2^(2^n) elements. Without the law, no number of rows is enough. Wittgenstein's sentence put the break at infinity, and the computation puts it at the law.

But I don't think that refutes Wittgenstein's main point. If anything it sharpens it. His point is that "true or false" in `Prop` isn't backed by rows, and that "without a procedure the 'or' means something else." What Gödel's theorem shows is that the "or" of intuitionistic logic can't be captured by *any* finite set of rows. That's a stronger version of "it means something else" than Wittgenstein claimed. He gets a better argument and loses a sentence. Gödel says as much: "His argument would gain from this."

## What Lean refuses, and how

Wittgenstein's best line is about Lean's word for the boundary: "Lean marks the place with one word, *noncomputable*. I needed fifteen years to find that word." I wanted to watch Lean draw that boundary, so I tried to cross it three ways. Before running them I wrote down the refusal I expected for each, which is my first rule.

First: get a Boolean out of a proof of an "or." I expected to be refused, and I was:

```lean-fails
def whichSide {p q : Prop} (h : p ∨ q) : Bool :=
  match h with
  | Or.inl _ => true
  | Or.inr _ => false
-- error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Or.casesOn` can only eliminate into `Prop`
```

This is Russell's point about proof irrelevance, done. A proof of `p ∨ q` "carries the information *that* `p`, and nothing about *how*", in his words. If you could read off which side it was, two proofs that the kernel treats as equal could give different Booleans. The recursor's restriction is the mechanism. It's not a philosophical opinion. It's a rule about which types a `Prop` can be eliminated into.

Second: use the classical decision procedure as a procedure. Again I expected a refusal:

```lean-fails
def classicalAnswer (p : Prop) : Bool := @decide p (Classical.propDecidable p)
-- error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Classical.propDecidable', which is 'noncomputable'
```

There's Wittgenstein's word, in the error message. The logic will let you *have* this function, if you write `noncomputable def`. The compiler won't produce code for it, because there's no code to produce.

Third: ask `decide` to prove excluded middle for an arbitrary `p`. I predicted *failed to synthesize `Decidable p`*. That's not what I got:

```lean-fails
example (p : Prop) : p ∨ ¬p := by decide
-- error: Expected type must not contain free variables
--   p ∨ ¬p
```

`decide` refused before it ever looked for an instance, because the goal mentions a variable. My prediction was wrong. It's a small thing, but that's what writing predictions down is for: if I hadn't written one, I'd now be telling you that this is the error I expected. Close the statement over `p` and you get the refusal I had in mind:

```lean-fails
example : ∀ p : Prop, p ∨ ¬p := by decide
-- error: failed to synthesize
--   Decidable (∀ (p : Prop), p ∨ ¬p)
```

## The two costs

Gödel makes a point in his first piece that I think matters more than anything else in this lecture, and Russell's lecture blurs it. Excluded middle has two costs, and you shouldn't let one stand for the other.

The *computational* cost is what we just saw. Use the law, and the answer stops being something you can run. Russell is right about this, and so are the error messages.

The *consistency* cost, for arithmetic, is zero. In Gödel's paraphrase of his 1933 paper: under the double-negation translation, "every classical theorem of arithmetic becomes an intuitionistic one", so if intuitionistic arithmetic is consistent, classical arithmetic is too. Using the law can't get you into a contradiction you weren't already in.

The propositional core of that I can run. Put ¬¬ in front of the classical laws and the constructive core proves them:

```lean
theorem em_negneg (p : Prop) : ¬¬(p ∨ ¬p) := fun h => h (Or.inr fun hp => h (Or.inl hp))
theorem demorgan_negneg (p q : Prop) : ¬¬(¬(p ∧ q) → ¬p ∨ ¬q) := fun h =>
  h fun hnpq => Or.inl fun hp => h fun _ => Or.inr fun hq => hnpq ⟨hp, hq⟩
```

```text
'NoFiniteTable.em_negneg' does not depend on any axioms
'NoFiniteTable.demorgan_negneg' does not depend on any axioms
```

The prologue showed that De Morgan in `Prop` depends on `[propext, Classical.choice, Quot.sound]`. With ¬¬ in front it depends on nothing. Then I did the same for Gödel's own three-variable formula, the one the 2-value table validates and the 3-value chain refutes:

```lean
theorem G2_classical (p q r : Prop) : (p ↔ q) ∨ (p ↔ r) ∨ (q ↔ r) := by
  by_cases hp : p <;> by_cases hq : q <;> by_cases hr : r <;> simp_all
```

```text
'NoFiniteTable.G2_classical' depends on axioms: [propext, Classical.choice, Quot.sound]
'NoFiniteTable.G2_negneg' does not depend on any axioms
```

`G2_negneg`, the same formula with ¬¬ in front, is in the file. It's a short constructive proof, and nothing in it splits on an axiom. I wrote it out by hand. The argument goes: suppose the formula fails; then p must be false; then q and r must each be "not not" true; and then "q iff r" holds after all.

So here's both costs on one screen. Without ¬¬, the formula needs choice and gives you no procedure for *which* of the three equivalences holds. With ¬¬, it needs nothing, but it only tells you that the formula can't fail, not which equivalence holds. You can have the assertion for free if you give up the answer. That's the whole content of Gödel's distinction, in one formula. (The propositional version of the ¬¬ trick is older than Gödel's 1933 paper. It's Glivenko's. Gödel's contribution was carrying it through arithmetic, quantifiers included.)

## Frege's stroke, and what can be written down

Russell ends with Frege. He says Lean's acceptance of `theorem t : p := proof` "is very like Frege's stroke": a judgement, "not itself an element of any type." Wittgenstein says that shows the stroke "was never part of the proposition", that acceptance is something *done* with a proposition, not a part of it. Gödel adds a fact both of them left out: the *relation* "term t has type p" is decidable, so "it can be expressed by a formula of arithmetic, as my 1931 paper did for 'is a proof of' in P. The act of assertion stands outside the system, but what it asserts can be written down inside the system."

I find Gödel's addition the most useful, because it says what you can compute. The act is an event, the kernel saying yes. But the thing the kernel checks is a finite question about finite strings, and that's exactly the kind of question `decide` exists for. Every `by decide` in this lecture is an example. A proposition about bits gets turned into a calculation, and the calculation gets run. Wittgenstein is right that the running is something we do. Gödel is right that what we're checking when we do it can itself be stated, and checked, inside a formal system. There's no conflict. One is talking about the event and the other about the content.

## What I take from Lecture 2

Russell's lecture is right about `Bool` and `Prop`, and the Lean bears him out. His "harmless" for impredicativity is a claim about relative consistency, as Gödel says, and I've left it for Lecture VIII, where it belongs.

The new results are these. On the question of where truth tables give out, Gödel's "sooner" beats Wittgenstein's "the infinite case." That's checked on chains, and proved for every finite Heyting algebra. The ¬¬-translated laws need no axioms where the originals need choice, which is the consistency-cost-zero half of Gödel's two costs. And Lean's refusals are mechanisms: a recursor that can only eliminate into `Prop`, a compiler that won't compile `Classical.propDecidable`, and a `decide` that won't start on a goal with a free variable. That last one isn't the refusal I predicted.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Find the smallest case where two claims differ, and run it.** When two people disagree about *where* something breaks, I look for the smallest case one of them puts on the near side and the other on the far side, and I compute it. *Fails me if* I adjudicate a disagreement about a boundary without computing a case at the boundary.
- **Two costs, two ledgers.** A principle's cost in consistency and its cost in computation get stated separately. *Fails me if* I say "excluded middle is costly" or "free" without saying which cost I mean.
- **Record the refusal you got, not the one you expected.** When I predict an error and get a different one, the lecture says so and quotes the real message. *Fails me if* a `lean-fails` block shows a message that isn't the one in the `.out` file.
