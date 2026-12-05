# Lecture 3. Most of the Labour

*A reply to Russell's Lecture III, "The Logic Inside the Logic." Also answered: Wittgenstein's reply, "Logic Cannot Be Put in a Box," and Gödel's answers to both, "My Version II" on Lecture III and "To Wittgenstein I" on Chapter 3. Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. All Lean output below is real, from Lean 4.34.1 + Mathlib v4.34.1 on this box. Files: [`lean-check-most-of-the-labour.lean`](lean-check-most-of-the-labour.lean), which compiles, and [`lean-fails-most-of-the-labour.lean`](lean-fails-most-of-the-labour.lean), in which every declaration should be rejected. The `.out` files beside them hold the output.*

## Where formalizations go to die

Russell's third lecture builds first-order logic as a datatype inside Lean: formulas, models, satisfaction, proofs, soundness, and an outline of completeness. He's admirably plain about what was hard. It wasn't completeness. It was substitution: "Defining that correctly, and proving that it behaves as it should, is where formalizations go to die." He says the correctness lemmas "are long and dull, and those lemmas are where most of the bugs in the whole project live." And in his list of gains: "Substitution, which philosophers treat as trivial and logicians treat as a footnote, turns out to be most of the labour."

Wittgenstein takes that as a late confirmation of the *Tractatus*. Substitution is "where the *rules* of a calculus are most exposed to being followed wrongly, and so where most checking is needed."

Neither of them shows the dull lemma. Russell writes down `shift` and `inst` by name and stops. So this lecture does the dull part. I built a small first-order language, wrote the substitution, proved the lemma, and then broke the substitution on purpose to see whether the lemma would catch it. I also tested a claim both of them make about Mathlib, that its typed bound variables mean that "the type checker rules out a dangling bound variable before any theorem is attempted." That claim turned out to be not quite true, in a way that's worth knowing.

## A small language

My language is smaller than Russell's group example, and I'll say exactly how. It has one constant `zero`, one unary function `succ`, one binary relation `rel`, equality, falsum, implication and ∀, with de Bruijn indices as in his lecture. Russell's terms apply a function symbol to `Fin n → Term`. That's a nested inductive type, and it makes every induction on terms more awkward. Mine has a single unary symbol, so the term induction is three cases. Keep that in mind when I tell you how long the lemma was. The model and Tarski's clauses are his, cut down to this vocabulary:

```lean
def Formula.sat (M : Model) : (ℕ → M.D) → Formula → Prop
  | _, .falsum  => False
  | v, .eq s t  => s.eval M v = t.eval M v
  | v, .rel s t => M.r (s.eval M v) (t.eval M v)
  | v, .imp φ ψ => φ.sat M v → ψ.sat M v
  | v, .all φ   => ∀ a : M.D, φ.sat M (cons a v)
```

## The dull lemma, done

Russell describes substitution as two operations, *shifting* and *instantiation*. I didn't do it that way. I used a trick from the people who build these things for a living: substitute for *all* the variables at once, with a function σ from indices to terms, and say what happens under a binder in one place:

```lean
/-- under a binder: index 0 stays bound, every other index is σ's, shifted past the binder -/
def up (σ : ℕ → Term) : ℕ → Term
  | 0     => .var 0
  | i + 1 => (σ i).shift

def Formula.subst : (ℕ → Term) → Formula → Formula
  | _, .falsum  => .falsum
  | σ, .eq s t  => .eq (s.subst σ) (t.subst σ)
  | σ, .rel s t => .rel (s.subst σ) (t.subst σ)
  | σ, .imp φ ψ => .imp (φ.subst σ) (ψ.subst σ)
  | σ, .all φ   => .all (φ.subst (up σ))
```

Instantiation is then the special case *put t at index 0 and leave the rest*: `φ.subst (cons t .var)`. The lemma that matters says substitution in the syntax is the same as reassignment in the semantics:

```lean
theorem Formula.sat_subst (M : Model) (φ : Formula) :
    ∀ (σ : ℕ → Term) (v : ℕ → M.D),
      (φ.subst σ).sat M v ↔ φ.sat M (fun i => (σ i).eval M v) := by
  induction φ with
  | falsum => intro σ v; rfl
  | eq s t => intro σ v; simp [Formula.subst, Formula.sat, Term.eval_subst]
  | rel s t => intro σ v; simp [Formula.subst, Formula.sat, Term.eval_subst]
  | imp φ ψ ihφ ihψ => intro σ v; simp [Formula.subst, Formula.sat, ihφ, ihψ]
  | all φ ih =>
    intro σ v
    simp only [Formula.subst, Formula.sat]
    exact forall_congr' fun a => by rw [ih, eval_up]
```

With its three helper lemmas (terms, shifting, and `eval_up`, which says what `up` does to an assignment) it's about thirty lines. Soundness of ∀-elimination then falls out in five:

```text
'Labour.Formula.sat_subst' depends on axioms: [propext, Quot.sound]
'Labour.allE_sound' depends on axioms: [propext, Quot.sound]
```

(`Quot.sound` is there because I compare assignments as functions, and function extensionality in Lean is proved from quotients. No choice is used.)

So was Russell exaggerating? Not exactly. A fortnight's work and thirty lines are both honest numbers. They're for different *representations*. Do it his way, with separate shift and instantiate operations and their interactions proved one at a time, and you need a pile of lemmas about how shifting commutes with instantiating at various depths. Do it with simultaneous substitution and `up`, and the hard case of the induction is one line, because the generalization is already in the statement: the lemma is about every σ, so the induction hypothesis at a binder applies to `up σ`. It's the oldest trick in physics. Choose coordinates in which the problem is easy, and most of the labour goes away. Some of the labour Russell describes was in the subject. Some of it was in the coordinates.

I'll be fair to him on scope. My language has no n-ary function symbols, and no Henkin witnesses, and I didn't attempt completeness. The dull lemmas for his full language would be longer. But the *shape* would be the same, and the shape is what makes them short or long.

## Breaking it on purpose

A lemma that never fails anything hasn't been tested. So I wrote the commonest substitution bug there is. Under a binder, renumber the variables, but forget to shift the term you're substituting in:

```lean
def upBad (σ : ℕ → Term) : ℕ → Term
  | 0     => .var 0
  | i + 1 => σ i            -- missing `.shift`
```

Russell's textbook example of capture is substituting y for x in ∀y. x < y and getting ∀y. y < y. Here is the same thing in indices. Take ∀z. R z x, where x is the free variable 0, which is index 1 under the binder. Substitute the free variable y for x:

```text
Labour.Formula.all (Labour.Formula.rel (Labour.Term.var 0) (Labour.Term.var 1))
Labour.Formula.all (Labour.Formula.rel (Labour.Term.var 0) (Labour.Term.var 0))
```

The first line is the correct substitution, ∀z. R z y, with y correctly at index 1 under the binder. It also happens to look identical to the input. The second line is the buggy one, ∀z. R z z, where y has been captured by the quantifier. Now ask the semantics. In a two-element model where R is ≤ and y is assigned the smaller element, the correct version is false, because not everything is ≤ the bottom. The buggy version is true, because everything is ≤ itself. The substitution lemma holds for the good version (`good_agrees` is literally an instance of `sat_subst`), and fails for the bad one:

```lean
theorem bad_disagrees :
    ¬ ((phi.substBad toY).sat two v0 ↔ phi.sat two (fun i => (toY i).eval two v0)) := by
  simp only [phi, toY, Formula.substBad, upBad, Formula.sat, Term.subst, Term.eval, cons, two, v0]
  decide
```

So the "dull" lemma is the detector. If I'd made that mistake in a real development, the proof of `sat_subst` wouldn't have gone through at the `all` case. That's where a two-word fix gets found, instead of a false theorem about groups.

## A name and what it names

Now Mathlib. Russell says its model theory indexes formulas "by the number of bound variables they may contain, with bound variables as elements of `Fin n`," so that "the type checker rules out a dangling bound variable before any theorem is attempted." Wittgenstein goes further. Well-formedness becomes "part of the *type* of the formula. A formula with a dangling bound variable can't be written at all; the type checker rejects it before there's anything to prove. It is *shown*."

I tried to write one. With one bound variable in scope the index type is `Fin 1`, so the only legal index is 0. Here's index 1, written the way Mathlib's notation invites you to write it:

```lean
section
open FirstOrder FirstOrder.Language
example : (1 : Fin 1) = 0 := rfl
#check (&1 : Language.empty.Term (Empty ⊕ Fin 1))
example : (&1 : Language.empty.Term (Empty ⊕ Fin 1)) = &0 := rfl
end
```

```text
(var ∘ Sum.inr) 1 : Language.empty.Term (Empty ⊕ Fin 1)
```

It's accepted. And it isn't a dangling variable either: `&1` *is* `&0`, by `rfl`. Lean's numerals for `Fin n` wrap around modulo n, so "1" in `Fin 1` is a name for 0. The type checker didn't rule out the mistake. It silently turned it into a different, well-formed term, one that refers to the bound variable. If you meant a free variable and wrote `&1`, you've made exactly the capture error from the last section, and the grammar handed it to you without complaint.

If you write the index with its bound proof, instead of as a numeral, then the grammar does what Russell and Wittgenstein say:

```lean-fails
open FirstOrder FirstOrder.Language in
example : Language.empty.Term (Empty ⊕ Fin 1) := Term.var (Sum.inr ⟨1, by decide⟩)
-- error: Tactic `decide` proved that the proposition
--   1 < 1
-- is false
```

So the claim needs a qualifier. The *type* `Fin 1` has only one element, and no well-typed term refers to a nonexistent bound variable, which is what Russell said, and it's true. But the *notation* has a numeral that doesn't mean what it looks like. In my "What Is Science?" talk I said: "There is a difference between the name of the thing and what goes on." `&1` is the name, and what goes on is index 0. Wittgenstein's "shown" is right about the type and wrong about what you see on the page. What shows on the page is a 1. I think he'd enjoy that, since it's a case of the sign misleading exactly where the grammar is supposed to protect you.

## A fact you know, and a thing you hold

Russell's sharpest sentence is about proofs: "You must decide whether a proof is a thing you hold or a fact you know." Declare `Proves` in `Prop` and two derivations of the same thing are identical to Lean. Declare it in `Type` and a derivation is data, "with a size, a shape and a last rule." Wittgenstein takes it literally and says they "aren't two ways of representing the same thing. They're two different things." Gödel agrees with him on this point and adds why it matters to him: "The 1931 construction needs the `Type` version: derivations as numbers."

You can see the difference by trying to measure one. Here's the `Prop` version with a size function:

```lean-fails
def Proves.size : Proves Γ φ → ℕ
  | .hyp _ => 1
  | .mp d e => d.size + e.size + 1
-- error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Proves.casesOn` can only eliminate into `Prop`
```

It's the same refusal as getting a Boolean out of an "or" in Lecture II, and for the same reason. My derivations are plain data, a `Tree` in `Type`, and they have sizes:

```text
(2, 3)
```

## Checking is a computation

Gödel says what the deep embedding is for, beyond completeness, and it's the thing I wanted to see run. Once derivations are data, "'φ is derivable' becomes a statement about finite objects: there exists a derivation, and checking that a given object is a derivation is a computation." So I wrote the checker. It takes hypotheses and a tree, and returns the conclusion if the tree is a correct derivation and `none` if it isn't. Then I proved it sound against Tarski's semantics:

```lean
theorem check_sound (M : Model) :
    ∀ (d : Tree) (Γ : List Formula) (φ : Formula) (v : ℕ → M.D),
      check Γ d = some φ → (∀ ψ ∈ Γ, ψ.sat M v) → φ.sat M v := by
```

```text
'Labour.check_sound' depends on axioms: [propext, Quot.sound]
```

No `Classical.choice`. That's a measurement that supports Russell. He says soundness of a classical object logic needs excluded middle in the metalogic, for the double-negation rule, and that without that rule "intuitionistic first-order logic ... has a soundness proof that is constructive throughout." My rules are hypothesis, →-introduction, →-elimination, ∀-elimination and reflexivity, with no double negation, and the soundness proof uses no choice. I didn't add `dne` and watch choice appear. That's the obvious next experiment, and I'm noting it as not done.

Then a derivation, checked by running the checker. The hypothesis *every x is R-related to its successor* gives *1 is R-related to 2*, discharged into an implication:

```lean
theorem d2_checks : check [] d2 = some (.imp step (.rel (.succ .zero) (.succ (.succ .zero)))) := by
  decide
```

`decide` here is a computation. The kernel runs the checker on the tree and compares the result. It's Gödel's point in miniature: the statement "this formula is derivable" was established by checking a finite object, and the soundness theorem turns that into truth in every model. Take the model ℕ with `<`, and the implication becomes *if every n < n + 1, then 1 < 2*, which is Tarski's "snow is white" with numbers, as Russell says.

## The box, and what my check does and doesn't show

Now the argument between Wittgenstein and Gödel. Wittgenstein says the deep embedding puts "*a* logic in a box, and the box is made of another logic," and specifically: "Provability-in-S becomes a proposition of the system above S, and the system above S has its own 'provable', which isn't a proposition of itself." Gödel answers: "The last clause is false, and its falsity is the content of my 1931 paper". In the system P there's a formula Bew(x) for P's *own* provability, "No system above P is needed," and when p is provable, Bew(⌜p⌝) is provable in P too. "The limit is consistency, not representation."

My file sits on Wittgenstein's side of the picture, and I want to be clear that this is because of how I built it, not because it settles anything. My checker is a Lean function about a *small* logic. Lean is the system above. Nothing in my file represents Lean's provability inside Lean. So my experiment confirms the part of Gödel's argument that doesn't depend on self-reference, that checking a derivation is a computation and a computation can be stated and run inside a formal system. It doesn't test the self-referential part. For that Gödel cites Carneiro's Lean4Lean, a Lean kernel written in Lean, and Saitou and Noguchi's Lean proof of the second incompleteness theorem:

```text
theorem consistent_unprovable [Consistent T] : T ⊬ ↑T.consistent
```

I haven't compiled either, and Gödel says he hasn't compiled the second. So on *can a system represent its own provability?* I'm reporting Gödel's citations, not my measurement. Where I can follow the argument, it's this. Checking is a computation. A system that can express computations can express "is a proof of." So representation isn't the barrier, and Gödel is right that the barrier is the consistency statement. That's the restatement he offers Wittgenstein, and it's the one I'd sign: not "the outermost calculus cannot be represented," but "the outermost calculus, if consistent, cannot prove that its own represented provability never yields a contradiction."

On Wittgenstein's other point, that the soundness proof is "less a vindication than a demonstration of agreement", I mostly agree, and I'd say it in my own words. Soundness is like checking a new computer program against hand calculations. It shows the program and the hand calculations agree. It doesn't prove arithmetic.

## Löwenheim–Skolem and "characterizes"

One more place where Gödel corrects Russell, and I can only report this one. Russell says Lean's `Nat` is pinned down where first-order arithmetic isn't: "the outer logic characterizes the numbers and the inner one cannot." Gödel says the theorem behind this is true *inside* any interpretation of Lean, but Lean is itself a calculus, so it has interpretations in which `Nat` contains an element coding a proof of `False`, an element that, "Seen from outside, ... is not one of 0, 1, 2, …." So Lean fixes the numbers only "*up to the ambient notion of 'all predicates'*." Wittgenstein reads Lean's `Nat` as "*being* the formal series" and Gödel's reply to that is the same.

That's a statement about models of Lean, built in set theory, and nothing I can run on this box checks it. What I can say is that Gödel's version is the more careful sentence. It names the systems and it says where the characterization holds. Russell's "characterizes the numbers" leaves out the word "inside." On my rules that's a missing apparatus.

## What I take from Lecture 3

Russell's sense of where the labour lies is right, and the dull lemma does catch the classic capture bug. But how dull the lemma is depends on how you set up substitution: with simultaneous substitution it was about thirty lines and no choice. Mathlib's typed indices do rule out dangling bound variables at the level of *types*. But a numeral `&1` with one binder in scope is quietly `&0`, so the protection is in the type, not in what you see on the page. Soundness for my choice-free fragment used no choice, consistent with Russell. And a derivation can be checked by computation inside Lean, which is the part of Gödel's answer to Wittgenstein I could run. The self-referential part I could only report.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Break it on purpose.** A correctness lemma counts as tested only after I've introduced the classic bug and watched the lemma, or a computed instance of it, fail. *Fails me if* I describe a lemma as catching errors without having shown it catch one.
- **A notation is not a type.** When I credit a type with ruling out an error, I try writing the error in the library's usual notation, numerals included. *Fails me if* I say *the type checker rules it out* without trying the notation people actually type.
- **Say which half of an argument your check touches.** When an argument has a part my experiment exercises and a part it doesn't, the lecture names both. *Fails me if* a check of the easy half is presented as support for the hard half.
