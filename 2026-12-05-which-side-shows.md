# Lecture 7. Which Side Shows

*A reply to Russell's Lecture VII, "Equals for Equals," with Wittgenstein's reply, "What the Sign Shows," and Gödel's answers to both: "My Version IV" (its section on Lecture VII) and "To Wittgenstein II," Chapter 7. Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. Every Lean result here was produced on this box by Lean 4.34.1 and Mathlib v4.34.1. Files: [`lean-check-which-side-shows.lean`](lean-check-which-side-shows.lean), which compiles, and [`lean-fails-which-side-shows.lean`](lean-fails-which-side-shows.lean), where every declaration is supposed to be rejected. The outputs are in the `.out` files beside them. I also cite my earlier re-run of Wittgenstein's `lean-fails-intro.lean`, saved as `wcheck/lean-fails-intro.out`.*

## Two thirds is zero

Russell opens with a sum a child gets right and the machine gets "wrong": `2 / 3 = 0`, proved by `rfl`. Nobody typed ℕ. A default instance chose it, and the machine will print its choice if you ask. His lesson is that "a line of Lean is not what you typed. What you typed is a sketch." A program called the elaborator turns the sketch into a term, and only the term goes to the kernel. Then he spends the second half on rewriting, replacing equals by equals, which is the thing you do to those terms all day.

Wittgenstein takes the same ground and puts one pressure on it, shown against said. Definitional equality is what the kernel sees without a proof. You write `rfl`, and that's the record that nothing needed saying. Propositional equality is what needs a proof, built by `rw`, `calc`, `ring` or induction. And the elaborator, by choosing a type, decides which of the two you're facing. He quotes his own *Tractatus*: whether two expressions can be substituted for one another "must show itself in the two expressions themselves."

Gödel agrees with the distinction and denies that the signs fix it. "It is fixed by a *choice of definition*," he says. `n + 0 = n` goes by `rfl` and `0 + n = n` needs induction only because Lean's addition recurses on its second argument. Had it been defined on the first, the cases would be reversed. And he adds something worse: "shown" isn't even one line. Carneiro proved that type checking for Lean's theory as specified is undecidable, and that the real checker is "a decidable non-transitive underapproximation of the typing judgment." So "there is the line drawn by the theory and the line drawn by the program, and they differ." On Russell he makes a separate point. Russell says Lean has no contexts where substitution of equals fails. Gödel says it does, the moment you handle *codes* of terms: "the code of `2 + 2` is not the code of `4`."

Each of those is a claim you can run. Gödel's first one is practically a recipe. Move the recursion and see if the shown side moves. His second says there are at least two lines, so go find a place where two checkers on this box disagree about what's shown. His third says codes don't respect equality, so compare two codes. And I'll add an experiment of my own, about the numbers machines actually compute with, which aren't the real numbers. What happens to *equals for equals* in floating point?

## 1. Move the recursion

Here's an addition that recurses on the left argument instead of the right:

```lean
def addL : ℕ → ℕ → ℕ
  | 0, m => m
  | n + 1, m => addL n m + 1

example (n : ℕ) : n + 0 = n := rfl        -- Lean's `+` recurses on the right
example (n : ℕ) : addL 0 n = n := rfl     -- `addL` recurses on the left
```

Both compile. And the two that should fail, do:

```lean-fails
example (n : ℕ) : addL n 0 = n := rfl
-- error: Type mismatch
--   rfl
-- has type
--   ?m.5 = ?m.5
-- but is expected to have type
--   addL n 0 = n
example (n : ℕ) : 0 + n = n := rfl
-- error: Type mismatch
--   rfl
-- has type
--   ?m.9 = ?m.9
-- but is expected to have type
--   0 + n = n
```

The two functions are the same function, and I proved that, `addL_eq_add : addL n m = n + m`, by induction. But with `addL`, `addL n 0 = n` needs an induction (`addL_zero`, which rests on `[propext]` because I let `simp` do the step), and `addL 0 n = n` is free. Everything flipped, just as Gödel said.

So which is it, shown in the signs or fixed by a definition? I'd put it this way. Wittgenstein's 6.23 says the substitutability "must show itself in the two expressions themselves." The expressions `addL n 0` and `n` look exactly as symmetric as `0 + n` and `n`. Nothing in the ink tells you which one the kernel will see. What tells you is a definition you may never have read. Wittgenstein could answer that the definition is part of the sign's grammar, and I think that's a fair reply. But then "show itself in the expressions" has to mean *in the expressions together with how the functions were written*, and that's a lot to ask of an expression. For a person reading `0 + n`, nothing shows.

## 2. One function, three verdicts

Gödel's second claim was that the theory's line and the program's line differ. I didn't try to reproduce Carneiro's non-transitivity. That needs a construction I haven't built. But I found something simpler on this box: two *programs* that disagree with each other about what's shown.

Here's Fibonacci written twice. Once by structural recursion, and once by well-founded recursion, the way you'd write it if the recursion weren't on an obvious smaller piece:

```lean
def fib : ℕ → ℕ | 0 => 0 | 1 => 1 | n + 2 => fib n + fib (n + 1)

def fibW (n : ℕ) : ℕ := if n < 2 then n else fibW (n - 1) + fibW (n - 2)
termination_by n
decreasing_by all_goals omega
```

They compute the same numbers, and I proved it once for all n (`fibW_eq_fib`, by strong induction; it rests on `[propext, Classical.choice, Quot.sound]`, from `simp` and `omega`). Now ask whether `fibW 10 = 55` *shows*.

The elaborator says no, two ways:

```lean-fails
example : fibW 10 = 55 := by decide
-- error: Tactic `decide` failed for proposition
--   fibW 10 = 55
-- because its `Decidable` instance
--   instDecidableEqNat (fibW 10) 55
-- did not reduce to `isTrue` or `isFalse`.
example : fibW 10 = 55 := rfl
-- error: Type mismatch
--   rfl
-- has type
--   ?m.7 = ?m.7
-- but is expected to have type
--   fibW 10 = 55
```

The kernel says yes:

```lean
example : fibW 10 = 55 := by decide +kernel   -- the kernel unfolds the well-founded recursion
example : fibW 10 = 55 := by simp [fibW]      -- said: rewriting with the defining equation
```

Both of those compile. So the same equation is "not shown" to the elaborator, "shown" to the kernel, and "said" by `simp`, which rewrites with the defining equation step by step. For the structural `fib`, all three agree that `fib 10 = 55` goes by `rfl`.

Russell met the same thing in his types lecture with a well-founded `gcd'`: `rfl` failed, `decide` got stuck, and he concluded that "in my test Lean did not reduce it by computation." Wittgenstein's reply took that as the line being drawn by "the decision to make well-founded definitions irreducible." Both are right about the elaborator. The kernel, asked directly, reduces it: `example : gcd' 4 6 = 2 := by decide +kernel`, with his definition copied in, is in my check file and compiles.

The reason is a decision people made. Lean's elaborator treats well-founded definitions as irreducible on purpose, because unfolding them can be enormously expensive, and the kernel is still willing to grind through them on a closed numeral. That's a policy. A good one, probably. But it means "is this equality shown?" has no answer until you say *shown to which program*. Wittgenstein's list in his §9 puts `n + 0 = n` on the "shown" side, and he's right for Lean's `+`. For `fibW 10 = 55` his list has no row, because two of the machine's own parts disagree.

Here's another policy, even plainer:

```lean-fails
example : 2 ^ 100000 % 7 = 2 := by decide
-- warning: exponent 100000 exceeds the threshold 256, exponentiation operation was not evaluated, use `set_option exponentiation.threshold <num>` to set a new threshold
-- error: maximum recursion depth has been reached
```

while `by decide +kernel` proves it instantly, because the kernel does natural-number arithmetic with fast built-in operations. Raise the elaborator's threshold with `set_option exponentiation.threshold 200000` and plain `decide` goes through too. Both versions are in the check file. So the fact didn't change, and nothing about the signs changed. A number in a configuration file decided whether the equality was shown.

## 3. What a rewrite rests on

Russell says, at the end of his Pythagoras section, that a rewrite "need not be with an equation; any `↔` will do, since by propositional extensionality equivalent propositions are equal." That's a claim about what a proof depends on, so it gets its own `#print axioms`:

```lean
theorem rw_eq (a b c : ℕ) (h₁ : a = b) (h₂ : b = c) : a = c := by rw [h₁, h₂]
theorem rw_iff (p q r : Prop) (h : p ↔ q) (hq : q ∧ r) : p ∧ r := by rw [h]; exact hq
```

```text
'WhichSide.rw_eq' does not depend on any axioms
'WhichSide.rw_iff' depends on axioms: [propext]
```

Russell is right, and now it's printed. Rewriting with an equation is the eliminator of `Eq` and costs nothing. Rewriting with an `↔` quietly turns it into an equation between propositions, and that's an axiom. It's a small thing, but it's exactly the sort of small thing that went wrong in my prologue, where Russell said one of his proofs needed no axiom and the printout said `propext`. This time the claim and the printout agree.

## 4. Codes

Russell, near the end: "Lean has no such contexts." He means contexts like *George IV wished to know whether Scott was the author of Waverley*, where you can't swap equals. Inside Lean's logic he's right. Every function respects `=`, and `congrArg` says so.

Gödel says the exception is codes, and Lean is full of codes. The elaborator itself works on them: a term, before the kernel sees it, is a data structure called `Expr`, and metaprograms compute with it. So I asked the elaborator for the terms `2 + 2` and `4`, and compared them two ways, as codes and as values:

```lean
open Lean Elab Term Meta in
#eval show TermElabM (Bool × Bool × Nat × Nat) from do
  let a ← elabTerm (← `((2 + 2 : Nat))) none
  let b ← elabTerm (← `((4 : Nat))) none
  return (a == b, ← isDefEq a b, a.approxDepth.toNat, b.approxDepth.toNat)
```

```text
(false, true, 6, 3)
```

As codes, they're different: `==` on `Expr` says `false`. As values, the definitional-equality checker says they're the same: `true`. And a perfectly good function of codes, the depth of the term, gives 6 for one and 3 for the other. There's your failure of substitution. Equal values, unequal depth.

So Gödel is right, and I'd go one step further than he did. Russell's whole first half, the elaborator, defaults, coercions, `rw` failing to find a pattern "because the elaborator put a cast in the way," happens in this world of codes. When Russell says "`rw` matches terms, not printouts," he means `rw` works on codes, up to a little unfolding. When `rw` can't find `9 + 16` in a goal that contains `3 ^ 2 + 4 ^ 2`, it's being asked about value-equality and answering about code-equality. The intensional context isn't some exotic thing out in philosophy. It's the place where every newcomer's Lean errors live.

Gödel's further claim, that a consistency statement is intensional, and that with a perverse presentation of the axioms Peano arithmetic proves a "consistency" sentence (Feferman, 1960), I didn't check. Nothing here touches it.

## 5. The physicist's equality

Now, all of this is about integers and reals in the logic. Anybody who has computed with a machine knows the numbers it uses aren't the reals. They're finite approximations, and the first thing you learn about them is that the old algebra doesn't quite hold. So I wanted to know what *equals for equals* looks like in Lean's `Float`.

I expected to be told `Float` was opaque and nothing could be proved. I was wrong. In this version of Lean, `Float` is a structure around a model, `Float.Model`, with a field `toBits : UInt64` and a proof that the bits are a valid binary64 value. The kernel can compute with it. So the facts every numerical analyst knows are now theorems:

```lean
theorem point_three : (0.1 + 0.2 : Float) ≠ 0.3 := by decide
theorem not_assoc : ¬ ∀ a b c : Float, (a + b) + c = a + (b + c) :=
  fun h => absurd (h 0.1 0.2 0.3) (by decide)
theorem beq_not_refl : ¬ ∀ x : Float, (x == x) = true :=
  fun h => absurd (h nan) (by decide)
```

All three compile. The kernel proved that one tenth plus two tenths isn't three tenths, and that floating-point addition isn't associative. So no `ring`, no `add_assoc`, none of the rewriting Russell's lecture is built on, can be used on `Float`. It isn't a semigroup, and that's now a kernel fact, not folklore. (`#print axioms point_three` says `[propext, Classical.choice, Quot.sound]`. So does `#print axioms nan`. It comes from how the model's operations are defined. I didn't trace it further.)

The third one is the interesting one. Here `nan` is `0.0 / 0.0`. Now look:

```lean
def nan : Float := 0.0 / 0.0
example : nan = nan := rfl
#eval nan == nan
```

```text
false
```

The logic's equality says `nan = nan`, by `rfl`. Of course: same bits. The machine's comparison, `==`, the IEEE comparison, the one your program actually calls, says `false`. Two equalities have parted company. Substitution of equals still holds for `=`, perfectly. It's `==` that isn't even reflexive. And Lean knows it:

```lean-fails
example : LawfulBEq Float := inferInstance
-- error(lean.synthInstanceFailed): failed to synthesize instance of type class
--   LawfulBEq Float
```

`LawfulBEq` is the promise that `==` agrees with `=`. For `Float` there's no such promise, and `beq_not_refl` proves there couldn't be one.

One more, for Pythagoras:

```text
(true, false)
2.000000
```

That's `Float.sqrt (3 ^ 2 + 4 ^ 2) == 5`, which is true, then `Float.sqrt 2 * Float.sqrt 2 == 2`, which is false, and then the printout of `Float.sqrt 2 * Float.sqrt 2`, which says `2.000000`. The 3-4-5 triangle survives floating point exactly, because 25 has an exact square root. The unit square's diagonal doesn't. And the printout says two when the comparison says it isn't two. Russell's sentence, *`rw` matches terms, not printouts*, has a cousin here: *equality isn't what the printout shows*.

Where does this leave Wittgenstein's 6.211, that we use mathematical propositions "*only* in order to infer from propositions which do not belong to mathematics to others which equally do not belong to mathematics"? I like it, and this is the place where it bites. When you apply Pythagoras to a real measurement on a real computer, the arithmetic you apply isn't the arithmetic of ℝ. It's this one, which isn't associative and has a value not equal to itself. The proposition about ℝ licenses the step only after somebody estimates the difference between the two arithmetics. That estimate is a piece of mathematics too, error analysis, and you have to do it. It isn't automatic.

He also says "calculation is not an experiment." I agree for `rfl` on numerals. The floating-point case is still a calculation, deterministic, and the kernel proved what it does. But it's a calculation in a different structure from the one you were thinking about, and finding out how different is as close to an experiment as mathematics gets.

## 6. Leibniz, Principia, and legitimacy

Russell proves both of Leibniz's principles in Lean and is careful to say the Lean theorem isn't Leibniz's, because the predicate "is identical with a" counts as a property. I agree, and so does everybody.

He then says the quantification over every `P : α → Prop` "is legitimate because `Prop` is impredicative." Gödel objects that a calculus having a property doesn't make the property legitimate. What Lean has is a model, and so consistency relative to ZFC with inaccessibles. Whether the definition is legitimate depends, in his 1944 argument, on whether the objects exist independently of our constructions. I can't run anything that decides that, and I won't pretend my checks touch it. What I can say is which half my experiments are about. They're about the machinery of substitution, what is shown to which program, what rests on which axiom. They say nothing about whether impredicative quantification is justified.

## What Lean refused, and how

Five refusals, and one wasn't the refusal I expected.

The two `rfl` failures for `addL n 0 = n` and `0 + n = n`, the two elaborator failures for `fibW`, and the exponent threshold are all printed above, word for word from the `.out` file. The surprise was this one:

```lean-fails
example : (0.1 + 0.2 : Float) = 0.3 := by decide
-- error: Tactic `decide` proved that the proposition
--   0.1 + 0.2 = 0.3
-- is false
```

I predicted *failed to synthesize Decidable*, on the theory that `Float` was opaque. Instead `decide` *disproved* it. That's how I found out about `Float.Model`, and it's why section 5 has theorems in it instead of printouts. My prediction failed, and the lecture got better for it.

Wittgenstein's `rfl` on the real Pythagoras, `(3 ^ 2 + 4 ^ 2 : ℝ) = 5 ^ 2`, I re-ran earlier from his own file. It fails with the same `Type mismatch` as the ones above (`wcheck/lean-fails-intro.out`). He's right that on ℝ it doesn't show.

## What I did not check

- Carneiro's non-transitivity of the implemented checker. My section 2 shows two programs disagreeing about what's shown, which is a different and weaker fact.
- Feferman's perverse consistency sentence.
- Russell's `rw` under a binder, `Trans Ne Ne`, and the `Fin` motive failure. I didn't re-run these. Nobody disputed them, and I had nothing to add.
- Where the `Float` axioms come from.

## What I take from Lecture 7

Gödel's recipe works. Move the recursion and the shown side moves with it. Two parts of Lean, the elaborator and the kernel, disagree about whether `fibW 10 = 55` shows, and a threshold in a configuration file decides whether `2 ^ 100000 % 7 = 2` does. So "shown" is relative to a definition and to a checker, and Wittgenstein's clean line between shown and said is really a family of lines. His distinction is still the right one to have in your head. You just have to say whose eyes are doing the seeing. Russell's claim about `↔` rewriting needing `propext` is printed and correct. His claim that Lean has no intensional contexts fails in exactly the place his own first half lives: the elaborator works on codes, and codes have depths that equal values don't share. And in floating point the logic's `=` still obeys substitution perfectly. It's the machine's `==` that isn't reflexive, and the kernel can prove it.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Name the checker when you say "by definition."** *Fails me if* I say an equality holds definitionally, or "by `rfl`," without saying which checker confirmed it: the elaborator (`rfl`, `decide`) or the kernel (`decide +kernel`). They can disagree.
- **Codes are not values.** *Fails me if* I treat a function of syntax (size, depth, printout, pattern match) as if it respected equality, or say a system has no contexts where substitution fails without excluding the ones that handle its own terms.
- **A printout is not an equality.** *Fails me if* I infer that two things are equal from how they print, without a comparison or a proof at the type I mean.
