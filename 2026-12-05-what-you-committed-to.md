# Lecture 0. What You Committed Yourself To

*A reply to Russell's Introductory Lecture (his Lecture 0), with what Gödel said about it in "My Version I" and "Against the Vicious Circle." Wittgenstein didn't reply to this lecture; see below. Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. Every Lean result quoted here was produced on this box by Lean 4.34.1 and Mathlib v4.34.1. The files are [`lean-check-what-you-committed-to.lean`](lean-check-what-you-committed-to.lean), which all compiles, and [`lean-fails-what-you-committed-to.lean`](lean-fails-what-you-committed-to.lean), where every declaration is supposed to be rejected. Their outputs sit beside them as `.out` files.*

## Who is answering what

Russell's introductory lecture is the one he added last and put first. Its subjects are propositions and quantifiers, the difference between valid and true, the contradiction of 1901, the barber, definite descriptions, a sketch of types, and what a proof checker buys you.

Wittgenstein didn't answer it. He says so in his introduction: "This book doesn't answer those. It answers the eight". "Those" are the introductory lecture, the ninth lecture, the glossary and the page on what was left out. So for this lecture there is no Wittgenstein reply to react to, and I won't make one up for him.

Gödel did answer it, in the first section of "My Version I." In "Against the Vicious Circle" he also took up Russell's remedy for the contradiction. I'll take those as they come.

## The one sentence I'd sign too

Here is the sentence from Russell's lecture that I like best:

> What this buys you is precise and limited. If Lean accepts a theorem, then the statement follows from Lean's axioms by Lean's rules, as checked by that program, on that version.

Gödel likes it too. He calls it "the most exact sentence in the series" and says "I would sign that." It tells you what the machine does and then stops.

Set it next to the sentence from my own trade that does the same job. In the first chapter of the physics lectures I said:

> The principle of science, the definition, almost, is the following: The test of all knowledge is experiment. Experiment is the sole judge of scientific "truth."

Russell has an exact parallel. "Validity is not truth," he says, and there are "two separate questions about any argument: whether it is valid, and whether its premises are true. Logic answers only the first." In physics we have the same two questions. Does the prediction follow from the law? That's mathematics. Is the law right? That's experiment. We spend our lives on the first so that we can do the second: you guess a law, work out what it says about something you can measure, and go measure it. Logic is the machinery in the middle that tells you what the guess commits you to.

So what does a mathematician have in place of the experiment? Russell answers in his last paragraph, and I think it is the deepest thing in the lecture. Logic "can tell you, with a precision that no other subject has, what you have committed yourself to by accepting them." The experiment that comes back and kills a premise is a consequence you can't live with. In 1901 the consequence was `False`.

## Comprehension failed its experiment

Here is the story told as a physicist would tell it. You have a law, called comprehension: every property picks out a class. Everybody believes it, and it's been used for years. Then somebody works out a consequence nobody had calculated, and the consequence is wrong. Not unlikely, not a surprise, but flatly wrong. So the law goes.

Russell's Lean version puts the whole law in the hypothesis, where you can see it:

```lean
theorem comprehension_false {α : Type} (mem : α → α → Prop)
    (comprehension : ∀ P : α → Prop, ∃ r, ∀ x, mem x r ↔ P x) : False := by
  obtain ⟨r, hr⟩ := comprehension (fun x => ¬ mem x x)
  exact iff_not_self (hr r)
```

I ran it, and then asked what it rests on. Russell's lecture doesn't ask that, and I've learned to ask it every time:

```text
'no_russell_class' does not depend on any axioms
'comprehension_false' does not depend on any axioms
```

*No axioms* is a measurement, and it tells you something. The step that does the work is `iff_not_self`, which turns `P ↔ ¬P` into `False`. That step is valid even in the most cautious logic people use, the one with no excluded middle, no choice and no extensionality. So the contradiction isn't sneaking in through some strong principle in Lean's foundations. Strip those away and it is still there. All of the `False` comes from the one premise on the screen. When the measurement and the law disagree and the measuring apparatus is that clean, it's the law that has to go.

Then you can write the verdict as a theorem in its own right:

```lean
theorem comprehension_refuted {α : Type} (mem : α → α → Prop) :
    ¬ (∀ P : α → Prop, ∃ r, ∀ x, mem x r ↔ P x) :=
  fun h => comprehension_false mem h
```

Russell says "it took a two-line argument to show us." That's true, and it's also the strange thing about mathematics compared with physics. Our experiments take years and cost money. His took two lines and nothing. But nobody did those two lines for a long time, because nobody thought the law needed testing. The first principle in the cargo cult talk applies to logicians too: "The first principle is that you must not fool yourself—and you are the easiest person to fool." You fool yourself most easily about the premise you never thought of as a premise.

## The barber, done three ways

Russell treats the barber fairly and then dismisses him. I'll get the history straight first, because it's easy to get wrong. What Russell actually said in his 1918 lectures, quoted in this lecture, is:

> I once had a form suggested to me which was not valid, namely the question whether the barber shaves himself or not.

That's all the 1918 text says on the point. It calls the barber an invalid form of the contradiction and doesn't spell out why. The sentence "there is no such barber" comes from the 2026 Russell, and he says so honestly: "I did not spell out the solution there, because it is obvious once you look for it: there is no such barber." So when you quote this, quote the 1918 sentence for 1918 and the 2026 sentence for 2026. Don't put the second one in the mouth of the first.

My prologue already did the bare barber, `¬ ∃ b, ∀ x, shaves b x ↔ ¬ shaves x x`, so I won't do it again. Russell makes two further claims about him that I hadn't checked, and I can.

**First claim:** both "the barber shaves himself" and "the barber does not shave himself" are false. People don't like that, because they think one sentence of a contradictory-looking pair has to be true. Russell's answer is his 1905 theory of descriptions. *The F is G* says, in his words, "that exactly one thing is F, and that it is G." He gives the definition in Lean, and I used it exactly as he wrote it:

```lean
def TheIs {α : Type} (F G : α → Prop) : Prop :=
  ∃ x, (F x ∧ ∀ y, F y → y = x) ∧ G x

theorem both_false {Person : Type} (shaves : Person → Person → Prop) :
    let IsBarber := fun b => ∀ x, shaves b x ↔ ¬ shaves x x
    ¬ TheIs IsBarber (fun b => shaves b b) ∧ ¬ TheIs IsBarber (fun b => ¬ shaves b b) := by
  intro IsBarber
  constructor
  · rintro ⟨b, ⟨hb, _⟩, _⟩
    exact iff_not_self (hb b)
  · rintro ⟨b, ⟨hb, _⟩, _⟩
    exact iff_not_self (hb b)
```

```text
'both_false' does not depend on any axioms
```

Both are false, with no axioms used. Look at what the two proofs actually do: they never look at the part after "and it is G." Each one takes the barber the description promises and blows up on his own definition, before any question about his shaving habits comes up. So the pair aren't contradictories. They share a false presupposition, and both fall with it. Russell says the real contradictory, "it is not the case that there is exactly one barber who shaves himself", is true. That's the first conjunct of `both_false`, and it's in the file as `contradictory_true`.

**Second claim:** the barber is a woman. Russell's village, with Alf and Barbara, compiles in his own lecture, and I have nothing to add except that it's the right answer. The paradox needed the hidden assumption that the barber is one of the men. Once that assumption is written down, you can drop it.

## The diagonal, by brute force

Now Gödel. He says Russell's lecture "doesn't go wrong in this lecture so much as stop too early." Russell shows that the class R, the barber and Cantor's diagonal "have one logical form and one short proof," and that each one proves something doesn't exist. Gödel's warning is that the same diagonal step, used in 1931, doesn't prove that anything fails to exist.

Before I argue about what a diagonal proves, I want to see one work, on a case small enough to check every instance. Take two things, call them 0 and 1. A *list* assigns to each of them a function from {0, 1} to {true, false}. The diagonal function takes the list, goes to entry i, reads off the value at i, and flips it:

```lean
def diag {α : Type} (f : α → α → Bool) : α → Bool := fun j => !(f j j)

theorem diag_not_in_range {α : Type} (f : α → α → Bool) (i : α) : f i ≠ diag f := by
  intro h
  have h2 : f i i = !(f i i) := congrFun h i
  cases hb : f i i <;> rw [hb] at h2 <;> exact absurd h2 (by decide)

-- all 2^4 = 16 functions Fin 2 → (Fin 2 → Bool), checked by the kernel
set_option maxRecDepth 100000 in
example : ∀ f : Fin 2 → Fin 2 → Bool, ∀ i, f i ≠ diag f := by decide
```

There are 16 possible lists, two entries each. The `decide` line has the kernel go through all 16 and confirm that neither entry ever equals the diagonal. That's the Babylonian check, the one you do before trusting the general proof. The general proof then says the same for any type at all, and it's clean:

```text
'diag_not_in_range' does not depend on any axioms
```

The opposite claim, that some list does contain its own diagonal, gets the treatment a wrong claim should get:

```lean-fails
set_option maxRecDepth 100000 in
example : ∃ f : Fin 2 → Fin 2 → Bool, ∃ i, f i = (fun j => !(f j j)) := by decide
-- error: Tactic `decide` proved that the proposition
--   ∃ f i, f i = fun j => !f j j
-- is false
```

Notice the wording. `decide` didn't just fail. It *proved the proposition is false*. A tactic that can't find something and a tactic that shows the thing isn't there are very different results, and Lean keeps them apart.

Mathlib's general version is the one Gödel quotes:

```text
@Function.cantor_surjective : ∀ {α : Type u_1} (f : α → Set α), ¬Function.Surjective f
```

So now, what does Gödel say the 1931 diagonal does instead? He takes care to say he's paraphrasing, because his Collected Works aren't at hand. Formulas and proofs of the system P get numbers, "x is a proof of the formula with number y" becomes an arithmetic relation, and substitution produces "a particular formula, the one the paper calls 17 Gen r." Then: if P is consistent, 17 Gen r isn't provable in P, and if P is ω-consistent, neither is its negation. In his words: "The conclusion is a fact about a definite formula and a definite system. It is not a contradiction, and it is not the non-existence of anything." He quotes his 1972 letter to Menger, which says the theorem "is just the opposite, namely a mathematical theorem within an absolutely uncontroversial part of mathematics, namely finitary number theory or combinatorics".

Here's how I'd put the difference, as somebody who uses the same equation for a spring and for a circuit. The mathematical step is identical: go down the diagonal and flip. What changes is what the flipped thing is about. In Cantor's case the flipped object would have to be on the list, and it can't be, so the list was incomplete. In Gödel's case the flipped thing is a sentence that gets built. It exists, you can write it down, it has a number. The flip is applied to *provability*, not to membership, so what comes out isn't *this doesn't exist*. It's *this system, P, doesn't prove this sentence, provided P is consistent*. It's the same trick in a different apparatus, with a different measured quantity.

It has to stay attached to its apparatus. The theorem is about P and systems like P, named formal systems that meet stated conditions. It isn't about Reason, and it isn't about minds. If you leave out the system's name, you've changed the theorem into a different claim, one nobody has proved.

## The order of quantifiers, and a countermodel

Russell says getting the order of quantifiers wrong "is the commonest error in the subject," and he gives the two forms: "Everyone has someone they love" is ∀x ∃y, and "There is someone whom everyone loves" is ∃y ∀x. "The second implies the first, and not the other way round."

The half that's true gets a proof, with no axioms:

```lean
theorem exists_forall_to_forall_exists {α : Type} (L : α → α → Prop) :
    (∃ y, ∀ x, L x y) → ∀ x, ∃ y, L x y :=
  fun ⟨y, hy⟩ x => ⟨y, hy x⟩
```

The half that's false is the more interesting one. First I tried the lazy way and asked Lean's library search to prove the converse:

```lean-fails
example (α : Type) (L : α → α → Prop) (h : ∀ x, ∃ y, L x y) : ∃ y, ∀ x, L x y := by
  exact?
-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions.
```

That error doesn't show the converse is false. It shows a search didn't find a proof. Those are different measurements, and you have to keep them apart. To *refute* the converse you need a world where the premise holds and the conclusion fails. Russell's own example gives one: on the natural numbers, every number has a larger one, but no number is larger than everything.

```lean
theorem converse_refuted :
    ¬ ∀ L : ℕ → ℕ → Prop, (∀ x, ∃ y, L x y) → ∃ y, ∀ x, L x y := by
  intro h
  obtain ⟨y, hy⟩ := h (· < ·) (fun x => ⟨x + 1, Nat.lt_succ_self x⟩)
  exact lt_irrefl y (hy y)
```

```text
'exists_forall_to_forall_exists' does not depend on any axioms
'converse_refuted' does not depend on any axioms
```

Now it's a theorem that the swap isn't a law of logic. The countermodel is the experiment, and the failed search was only a rumour.

## Types: give the question a meaning and see what happens

Russell shows how Lean turns away his class R:

```lean-fails
def R : Set (Set ℕ) := {x | x ∉ x}
-- error(lean.synthInstanceFailed): failed to synthesize instance of type class
--   Membership (Set ℕ) (Set ℕ)
```

I ran it and got exactly his message. His gloss is: "It does not say the answer is no. It says the question has not been given a meaning". I'd say that more mechanically. The error names a missing *instance*: Lean has no rule telling it what *a set of numbers is a member of a set of numbers* means. So, physicist that I am, I gave it one. I picked a deliberately silly one, *s is a member of t when s equals t*, just to see what would happen:

```lean
section
local instance silly : Membership (Set ℕ) (Set ℕ) := ⟨fun s t => s = t⟩
def R' : Set (Set ℕ) := {x | x ∉ x}
#check R'
theorem R'_empty : R' = ∅ := by
  ext x
  simp only [R', Set.mem_ofPred_eq, Set.mem_empty_iff_false, iff_false, not_not]
  exact rfl
#print axioms R'_empty
end
```

```text
R' : Set (Set ℕ)
'R'_empty' depends on axioms: [propext, Classical.choice, Quot.sound]
```

R is now a perfectly good object. Under my silly meaning it's empty, because every set equals itself. (The three axioms come from set extensionality and the `not_not` step in that proof. They aren't in the definition.) Does the paradox come back? Ask whether R′ is a member of itself:

```lean-fails
example : R' ∈ R' := sorry
-- error(lean.synthInstanceFailed): failed to synthesize instance of type class
--   Membership (Set (Set ℕ)) (Set (Set ℕ))
```

No. Giving the question a meaning at one level didn't give it a meaning one level up. R′ lives in `Set (Set ℕ)`, so asking about R′ ∈ R′ asks for membership between things of that type, and nobody has defined that. That's the mechanism behind Russell's sentence: the hierarchy isn't a ban on a particular question. It's that the question about the top object always needs a rule at a level that hasn't been built yet. You can keep giving meanings, one level at a time, and the self-membership question keeps moving up out of reach. I find that more convincing than his "It is not a sentence at all." It's something you can do, and watch fail, and watch fail again one level higher.

Gödel adds something Russell left out: "There were two answers by 1908, not one: Russell's types, and Zermelo's axioms for set theory." Lean takes from both: `Set α` is the type `α → Prop`, and Mathlib's `ZFSet` is Zermelo's line. That matters for my experiment. In Zermelo's sets, membership *is* defined between any two sets, and the paradox is blocked in a different place: you're only allowed to carve a subset out of a set you already have. My silly instance showed the type-theoretic block. Zermelo's block is a different apparatus that measures the same thing.

## Gödel on axioms, and the only experiment mathematics has

In "Against the Vicious Circle," Gödel defends treating classes as real objects. He wrote that "the assumption of such objects is quite as legitimate as the assumption of physical bodies and there is quite as much reason to believe in their existence." When someone compares mathematics with physics, I listen, because I know where the physics side gets tested.

Russell pressed him on exactly the right point. We believe in bodies because they explain what we see, and a bad guess gets caught by an observation that doesn't fit. So what plays that role for classes? Gödel took the question seriously and named a test case, the continuum hypothesis. He holds it false because of "highly implausible consequences," and he gives a second criterion, an axiom's "success," which "means fruitfulness in consequences, in particular in 'verifiable' consequences, i.e., consequences demonstrable without the new axiom, whose proofs with the help of the new axiom, however, are considerably simpler and easier to discover."

That's the closest a logician has come to describing my job. An axiom earns its place the way a physical law does, by what you can do with it. The verifiable consequences are like checking a new theory against the old one wherever the old one already worked.

Then Gödel makes the concession that I think settles it, and he deserves credit for making it himself: "If a verifiable consequence came out false, that would in the end be a contradiction with arithmetic again." So in mathematics there's exactly one kind of experiment that can *refute* anything, and that's a contradiction. Everything else, implausibility and fruitfulness, is evidence for a judgment and never refutes it. He says so: "None of this is a proof, and I don't claim it is."

Put that next to Russell and you see what the machine is for. The one experiment that can kill a mathematical premise is finding a contradiction among its consequences, and that's exactly the experiment a proof checker runs without getting tired. It can't tell you which axioms to believe. But when you write `comprehension` as a hypothesis, it will find the two lines Frege and Russell didn't find, and it will tell you they rest on no axioms of its own. That's the whole of Russell's last sentence: the machine "will not choose your premises for you. What it will do is refuse to let you forget any of them."

## A small measurement: what does 2 + 2 = 4 rest on?

Russell says *Principia* took hundreds of pages to reach 1 + 1 = 2, and that a machine "that checks every step, and does not tire or flatter, is what we needed and did not have." Fine. But the machine reports something *Principia* never could: what a particular proof of a particular fact used. I proved the same equation three ways:

```lean
theorem tpf_rfl : (2 : ℕ) + 2 = 4 := rfl
theorem tpf_norm : (2 : ℕ) + 2 = 4 := by norm_num
theorem tpf_decide : (2 : ℕ) + 2 = 4 := by decide
```

```text
'tpf_rfl' does not depend on any axioms
'tpf_norm' depends on axioms: [propext]
'tpf_decide' does not depend on any axioms
```

The same statement gives two different answers. Wittgenstein's introduction file, which I re-ran this morning, has `two_plus_two` by `norm_num` and gets `[propext]` too, which agrees with my second line. So the axiom list measures the *proof*, not the statement. If you want to say *2 + 2 = 4 needs no axioms*, say which proof you mean, because `norm_num` takes a path through propositional extensionality and `rfl` doesn't. This is the same lesson as Russell's `bool_em` in my prologue, met again on the simplest equation there is.

## What I take from Lecture 0

Russell's introduction is mostly right, and I checked the parts I could. Comprehension's contradiction rests on no axioms of Lean's. Both barber sentences are false under his own definition of "the," with no axioms. His quantifier claim holds in one direction and is refuted in the other by a countermodel, not by a failed search. His type error is real, and I can explain its mechanism: giving the question a meaning at one level just pushes it up a level.

Gödel's correction is the part I'd underline. The diagonal is a technique, not a conclusion. In Cantor's apparatus it shows a list is incomplete. In Gödel's it builds a sentence and measures a named system's provability. You have to name the apparatus every time.

Wittgenstein said nothing about this lecture, and I've said nothing on his behalf.

## Rules this lecture adds

These are appended to [RULES.md](RULES.md), and I can fail them:

- **A failed search is not a refutation.** `exact?` failing, or a search coming up empty, gets reported as "not found," never as "false," until I have a countermodel or a `decide` that *proves* the negation. *Fails me if* I write *Lean shows X is false* when all Lean showed was that it couldn't find a proof.
- **The axiom list belongs to the proof, not the statement.** *Fails me if* I say a statement "needs" or "needs no" axiom without naming the proof whose `#print axioms` I ran.
- **Name the apparatus when you reuse a technique.** When the same mathematical step shows up in two results, I say what each one is about, its system, its objects, its quantity. *Fails me if* I let "diagonal argument" stand in for a conclusion without saying whose and about what.
