# Lecture 8. Two Witnesses

*A reply to Russell's Lecture VIII, "The Types Under the Proofs," with Wittgenstein's reply, "The Rule Under the Types," and Gödel's answers: "My Version IV" (its section on Lecture VIII), "To Wittgenstein II," Chapter 8, and his two seminar lectures, "Against the Vicious Circle Principle" and "Appendix B and \*89.16." Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. Every Lean result here was produced on this box by Lean 4.34.1 and Mathlib v4.34.1. Files: [`lean-check-two-witnesses.lean`](lean-check-two-witnesses.lean), which compiles, and [`lean-fails-two-witnesses.lean`](lean-fails-two-witnesses.lean), where every declaration is supposed to be rejected. The outputs are in the `.out` files beside them.*

## What's under the floor

Russell's eighth lecture goes under the proofs to the type theory: Pi types, universes, the impredicative `Prop`, two kinds of equality, inductive types and their recursors, Church, Curry–Howard, induction in practice, and a history he calls a history of corrections. His last word is about the motive, the thing you choose when you prove something by induction: "The kernel checks the choice and does not make it."

Wittgenstein takes that sentence as his text and goes one floor further down. Under the types there's a rule, and under the rule a practice of following it. "Wenn ich der Regel folge, wähle ich nicht": when I follow the rule, I don't choose. On existence proofs he says Lean has turned his old "that's nonsense," about setting off to search because a proof guarantees you'll find something, into a typing rule: you can't take a proof of `∃` apart to get a number. And he says the *kind* of existence proof always matters. Russell's Euclid names its prime, and a proof by contradiction doesn't. "Der Beweis gehört zur Grammatik des Satzes": the proof belongs to the grammar of the proposition.

Gödel goes after three things. First, Lean's universe levels look like Russell's orders, a ladder either way, but they measure a different thing: "A universe level in Lean measures the *size of a type* ... It does not measure the *complexity of a definition*." Second, against Wittgenstein: Lean doesn't refuse the search. `Nat.find` takes a `Prop` proof and returns a number. "He is right that `∃` cannot be taken apart into data. He is wrong that Lean refuses the search." Third, the declaration of the naturals "does not avoid an axiom of infinity. It *is* one, stated as a rule." Behind all of it are his two seminar lectures, on the vicious circle principle and on the failed lemma \*89.16 of *Principia*'s Appendix B, where the trouble was induction at the wrong order.

These are claims about things you can build, so I built four of them. Two proofs of one existence statement, to see what each one can give you. A pupil who goes on "in the same way" after a thousand, to see what separates him from the rule. A motive, to see who chooses it. And the naturals, to count what infinity costs.

## 1. Two proofs, two numbers

Here's the statement: for every n there's a prime bigger than n. I wrote Euclid's proof so that the prime is a definite term, the smallest prime factor of n! + 1. Then I made two pieces of *data* that both carry a prime above n, a value in the subtype `{p // n < p ∧ p.Prime}`:

```lean
/-- Euclid's construction, kept as data. -/
def euclidSig (n : ℕ) : {p // n < p ∧ p.Prime} := ⟨_, euclid_lt n, euclid_prime n⟩
/-- Gödel's route: search, with the existence proof guaranteeing the search ends. -/
def findSig (n : ℕ) : {p // n < p ∧ p.Prime} := ⟨Nat.find (ex_big n), Nat.find_spec (ex_big n)⟩
```

The first takes the number from the construction. The second does what Gödel described: hands the existence proof to `Nat.find`, which searches 0, 1, 2, … for the first number with the property, the proof guaranteeing the search ends. For n from 0 to 11, the pairs (Euclid's prime, the searched prime), compiled:

```text
[(2, 2), (2, 2), (3, 3), (7, 5), (5, 5), (11, 7), (7, 7), (71, 11), (61, 11), (19, 11), (11, 11), (39916801, 13)]
```

They often agree, and they often don't. At n = 3, Euclid's construction gives 7, since 3! + 1 = 7, and the search gives 5. At n = 11, Euclid gives 39,916,801, because 11! + 1 happens to be prime, and the search gives 13. The kernel confirmed the n = 3 pair and proved the two pieces of data different:

```lean
theorem e3 : (euclidSig 3).val = 7 := by decide +kernel
theorem f3 : (findSig 3).val = 5 := by decide +kernel
theorem sigs_differ : euclidSig 3 ≠ findSig 3 := ...  -- three lines, in the check file
```

Now the same two facts as *propositions*:

```lean
example : (⟨7, by norm_num, by norm_num⟩ : ∃ p, 3 < p ∧ p.Prime) = ⟨5, by norm_num, by norm_num⟩ := rfl
```

That compiles. A proof that uses 7 and a proof that uses 5 are *the same proof*, by `rfl`. That's proof irrelevance, built into the kernel. In `Prop`, which witness you used is forgotten.

So, who was right?

**Wittgenstein** is right that the difference between proofs is real. Euclid's proof and the search really do contain different numbers, 7 and 5, and the moment you keep them as data, Lean says they're different. His "the grammar of 'there exists' depends on which proof you have" is true *in `Type`*. In `Prop`, Lean has decided, by a rule, that it isn't.

**Gödel** is right that Lean doesn't refuse the search. `Nat.find` got a number out of a proof in `Prop`. But look *which* number. Not Euclid's 7. The search ignores the proof's witness completely and returns the least prime above 3. And here's the thing I didn't see until I ran it. It *has* to ignore it:

```lean
theorem find_indep (h h' : ∃ p, 3 < p ∧ p.Prime) : Nat.find h = Nat.find h' := rfl
```

That compiles, by `rfl`. Any two proofs give the same answer, because any two proofs are the same proof. So whatever number you get out of a `Prop` can't depend on which proof you had. That's the mechanism. The least witness is the kind of number that survives proof irrelevance, a canonical one, the same whoever proved it. Euclid's 7 isn't canonical. It's a fact about one construction, and you can only keep it in `Type`.

So Gödel and Wittgenstein aren't really contradicting each other here. They're describing two halves of one rule. From `Prop` you can get a number by a search whose termination the proof guarantees, and that number won't know which proof you gave. If you want the number the proof built, you have to keep the proof as data. Russell's sentence, "A proof that something exists cannot be used to compute which thing," needs one word changed: it can't be used to compute *its own* thing.

There's one more thing in that table I like. At n = 11, Euclid's proof gives a number of eight digits and the search gives 13. Euclid's construction does more than prove the search ends. It gives a *bound* on how long the search can take, since you'll hit a prime by n! + 1 at the latest. A purely classical proof gives no bound at all. `Nat.find` still terminates, through the accessibility predicate, but nothing in the proof tells you when. In Gödel's 1958 terms, which he quotes, the executability of the search rests on a proof and isn't evident from the definitions. That's his footnote 5 exactly, and the table shows the difference in practice: one proof hands you a ceiling, the other just a promise.

And Wittgenstein's line from the Big Typescript, "'wenn wir nur lange genug suchen' heißt garnichts," *"if only we search long enough" means nothing at all*? For a decidable property of numbers, Gödel has given it a precise sense, and Lean runs it. I'd still give Wittgenstein half: it means nothing *quantitative*. "Long enough" has a meaning, but without a construction it has no number.

One refusal belongs here. Take the witness by choice instead of by search:

```lean-fails
def chooseBig' (n : ℕ) : ℕ := Classical.choose (...)  -- full term in the fails file
-- error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Classical.choose', which is 'noncomputable'
```

Choice gives you *a* witness with no procedure. Search gives you *the least* witness with a procedure. The construction gives you *its* witness with a procedure and a bound. Three different things, all called *getting the number from the proof*.

## 2. The pupil after a thousand

Wittgenstein brings back the pupil from the *Investigations*, trained on "+2", who goes on past 1000 writing "1000, 1004, 1008, 1012" and says "Ich bin doch auf die gleiche Weise fortgefahren!" But I did go on in the same way! What makes Russell's `Nat.rec` with step `ih + 2` the doubling function, and not something that agrees with doubling up to 1000 and then does something else?

Here's the rule, and here's the pupil:

```lean
def dbl (n : ℕ) : ℕ := Nat.rec (motive := fun _ => ℕ) 0 (fun _ ih => ih + 2) n
def pupil (n : ℕ) : ℕ := if n ≤ 1000 then 2 * n else 2 * n + 2 * (n - 1000)
```

The pupil's outputs after n = 1000 go 2000, 2004, 2008, 2012, steps of four, just like Wittgenstein's pupil. The compiled table of (n, rule, pupil):

```text
[(1000, 2000, 2000), (1001, 2002, 2004), (1002, 2004, 2008), (1003, 2006, 2012), (1004, 2008, 2016)]
```

I ran this pupil once already, in my prologue, and got the same agreement up to 1000. I repeat the two kernel facts here only because the new part needs them. They agree everywhere up to 1000, all 1001 cases checked by the kernel, and they part at 1002:

```lean
theorem agree_to_1000 : ∀ n < 1001, dbl n = pupil n := by decide +kernel
theorem part_at_1002 : dbl 1002 ≠ pupil 1002 := by decide +kernel
```

So no amount of checking below 1000 can tell the rule from the pupil. That's Wittgenstein's point, and it's a theorem now. What *does* separate them for every n is this:

```lean
theorem dbl_eq (n : ℕ) : dbl n = 2 * n := by
  induction n with
  | zero => rfl
  | succ k ih => simp only [dbl] at ih ⊢; rw [ih]; ring

example : dbl (10 ^ 100) = 2 * 10 ^ 100 := dbl_eq _
```

The pupil can't satisfy that theorem, and the kernel checked the induction step *once*, not a thousand times. That's the whole difference between the rule and the pupil, in Lean. It isn't a longer run. It's a different kind of proof.

Then there's the value at 10¹⁰⁰. Wittgenstein says the value of the recursor at 10¹⁰⁰ "isn't sitting anywhere waiting to be read off. It's what the kernel *would* produce if it ran." So I asked the kernel to run it:

```lean-fails
example : dbl (10 ^ 100) = 2 * 10 ^ 100 := by decide +kernel
-- error: (kernel) deep recursion detected, use `set_option maxRecDepth <num>` to increase the limit
```

It took about seventy-five seconds to give up. So the kernel won't produce it, not on this box and not on any box, since it would have to peel off 10¹⁰⁰ successors one at a time. And yet the value is settled, in one line, by `dbl_eq`. I'd correct Wittgenstein slightly. The value at 10¹⁰⁰ isn't what the kernel would produce if it ran. Nothing will ever run that far. It's what the *induction* says. We know it the way we know what a law says about a case nobody will ever measure. The rule is more than the run.

His §219 says "the steps are already taken" is a symbolic description. In Lean you can see what the symbol stands for. It's a typing rule for the recursor: given a base case and a step, you get a value at every n. The kernel checks that the step has the right type, once, and that's the license for all the n it'll never visit. Whether we *accept* that license is what Wittgenstein calls agreement in form of life. I don't think a program settles that. But the program shows you exactly which piece of the practice you're agreeing to. It's one rule, and it's printed.

## 3. Who chooses the motive?

Russell's example of choosing a motive is list reversal with an accumulator. Induction on the list with the accumulator fixed gets stuck. My run of it:

```lean-fails
theorem revAux_bad (l acc : List ℕ) : revAux l acc = l.reverse ++ acc := by
  induction l with
  | nil => simp [revAux]
  | cons x xs ih => simp [revAux, ih]
-- error: unsolved goals
-- ...
-- ih : revAux xs acc = xs.reverse ++ acc
-- ⊢ revAux xs (x :: acc) = xs.reverse ++ x :: acc
```

Same stuck goal as Russell's, and the same one I got in my prologue. One thing neither of us printed: in my run, Lean's linter adds a warning, "This simp argument is unused: ih." The machine is telling you your induction hypothesis doesn't fit the goal. That's the diagnosis Russell says the stuck goal gives a person, and here a program says it in words.

His cure is `induction l generalizing acc`, a choice of motive, and the lesson is "The kernel checks the choice and does not make it." Wittgenstein: "The motive was designed." Fine. But Lean 4 generates a *functional induction* principle from every recursive definition, so I looked at the one for `revAux`:

```text
@revAux.induct : ∀ {α : Type u_1} (motive : List α → List α → Prop),
  (∀ (acc : List α), motive [] acc) →
    (∀ (x : α) (xs acc : List α), motive xs (x :: acc) → motive (x :: xs) acc) → ∀ (a a_1 : List α), motive a a_1
```

Look at the motive. It takes *both* arguments, the list and the accumulator, and the hypothesis in the step is at `x :: acc`. That's the generalized motive, the one Russell says a person has to invent. Lean generated it, from the shape of the definition, with no person choosing anything. And it works:

```lean
theorem revAux_fun (l acc : List ℕ) : revAux l acc = l.reverse ++ acc := by
  fun_induction revAux l acc <;> simp_all
```

That compiles. I never wrote `generalizing`, and I never wrote a motive.

So is Russell wrong? Not exactly. The kernel still didn't choose. The elaborator did, from the definition. And the definition was written by a person, who put the accumulator there as an argument that changes on each call. So the choice didn't disappear. It *moved*, from the proof into the definition. Whoever wrote `revAux` with a changing accumulator had already made the decision `generalizing acc` records. Functional induction reads that decision back out of the code.

This is what I'd want anyone to notice about claims like *only a person can do X*. When a machine starts doing X, don't argue about whether it understands. Go find where the person's choice went. Here it went into the recursion of the function. I haven't measured how often that trick works. It won't work when the proof needs a motive that no definition carries, like Russell's strong induction, whose motive "for every m below n" isn't the shape of any function in sight. So "the motive was designed" survives. It just isn't always designed at the moment you write the proof.

## 4. What infinity costs

Russell says Whitehead and he "needed an axiom of infinity" and that in Lean "infinity comes with the declaration." Wittgenstein says that's his 5.535: infinity is *shown* by the form of the declaration, not asserted. Gödel says the declaration "*is*" an axiom of infinity, stated as a rule, and that no set-theoretic model of Lean exists without an infinite set.

What can be checked is what the declaration gives you. Dedekind's definition of an infinite set is one with a map into itself that's one-to-one and not onto. Successor on ℕ:

```lean
theorem dedekind : Function.Injective Nat.succ ∧ ¬ Function.Surjective Nat.succ :=
  ⟨fun _ _ h => Nat.succ.inj h, fun h => match h 0 with | ⟨_, hm⟩ => Nat.noConfusion hm⟩
```

```text
'TwoWitnesses.dedekind' does not depend on any axioms
```

No axioms. Not even `propext`. The infinity is all in the rules for inductive types, the injectivity and no-confusion that the declaration generates.

Now here's where I side with Gödel, and it's about how to read a printout. "Does not depend on any axioms" means that no *declared* axiom was used. It doesn't mean nothing was assumed. The rules for inductive types are assumptions, built into the kernel instead of listed. `#print axioms` doesn't count them, any more than it counts the impredicativity of `Prop`. So the printout is consistent with both Wittgenstein's and Gödel's descriptions. It shows that the work an axiom of infinity did in *Principia* is done by a rule in Lean. Whether you call that rule "shown" or "assumed" is the disagreement, and the printout can't settle it. What it can do is stop anyone from reading "no axioms" as "free." The rule has the full strength Gödel says, since its consistency is known only relative to set theory with an infinite set and more.

That connects to Gödel's seminar on Appendix B. There Russell conceded that if "propositional function of order n" is meant for every n, "the hierarchy is already indexed by the natural numbers, which are exactly what Appendix B set out to define." Lean is honest about the same thing. Its universe levels are indexed by natural numbers too, and its `Nat` is a primitive rule. Nobody is trying to derive arithmetic from something without arithmetic in it. I think that's the right lesson from \*89.16. You don't get the numbers from logic without putting them somewhere first. Lean puts them in a rule, out in the open, where you can see them.

## 5. Ladders, orders and "consistent"

Two short corrections I accept from Gödel, because I checked what could be checked.

**Levels aren't orders.** Russell compares Lean's universe ladder to his ramified one. Gödel showed, with `#check`, that a predicate on ℕ defined by quantifying over all predicates, or over a universe five levels up, still has type `ℕ → Prop`. Lean's levels measure how big a type is, not how complicated its definition is, and Lean has no orders. My `find_indep` is a small instance. It quantifies over all proofs of an `∃` and is itself just a proposition.

**"Consistent" needs "relative to."** Russell says "A consistent system, Lean's `Prop` among them, shows the prohibition was stronger than it needed to be." What's known is consistency relative to ZFC with inaccessible cardinals, from Carneiro's model. That's a strong result, but it isn't consistency, period. My `dedekind` printout is a reminder of why it matters. The rules that look free are exactly the ones whose consistency is borrowed from set theory.

And on the vicious circle: Gödel's argument that the first form of the principle forbids classical analysis is about legitimacy, and whether impredicative definitions are allowed depends, for him, on whether the objects exist independently of us. My experiments don't touch that, and I'm not going to pretend they do.

## What Lean refused, and how

Four refusals, all printed above from the `.out` file: the stuck `revAux_bad`, with its linter warning; the uncompilable `Classical.choose`; the kernel's deep recursion at 10¹⁰⁰; and this one, Russell's large-elimination rule caught in the act:

```lean-fails
def witness (h : ∃ p : ℕ, 3 < p ∧ p.Prime) : ℕ := match h with | ⟨p, _⟩ => p
-- error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`
```

That's the rule Wittgenstein says turned his "nonsense" into grammar. Section 1 shows what the rule is protecting: if this were allowed, `witness` applied to the 7-proof and to the 5-proof, which are equal by `rfl`, would give 7 = 5.

## What I did not check

- Russell's history, dates and attributions. Gödel checked the Coquand–Paulin phrase. I checked nothing there.
- Girard's paradox. Lean can't state `Type : Type`, and I didn't build the paradox in a deep embedding.
- Anything about \*89.16 itself. I relied on Gödel's account and Russell's concession.
- How often functional induction supplies the motive a person would have chosen. One example isn't a frequency.

## What I take from Lecture 8

Two proofs of the same existence statement carried different primes, 7 and 5, and as propositions Lean called them the same proof. `Nat.find` gets a number out of a `Prop` the only way proof irrelevance allows, by a search whose answer can't depend on the proof. Gödel's search and Wittgenstein's grammar are two halves of that one rule. The pupil agrees with the rule on all 1001 cases up to 1000, and only the induction separates them. The kernel can't run the recursor to 10¹⁰⁰, but the induction gives the value in one line. Russell's motive for list reversal was generated by Lean from the definition, so the choice he credits to a person had moved into the code. And the infinity of ℕ costs no declared axioms and a rule whose consistency is borrowed from set theory, which is what Gödel says and what the printout can't show by itself.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Zero axioms isn't zero assumptions.** *Fails me if* I report "does not depend on any axioms" as if the result assumed nothing, without saying which rules of the type theory (inductive types, impredicative `Prop`, universes) it rests on.
- **Ask which number a proof can give.** When an existence proof is used to produce a number, I say whether the number is the construction's own witness (which needs data, `Type`), a canonical one found by search, or a choice with no procedure. *Fails me if* I say a witness was "extracted from the proof" when it was found by a search that ignores the proof.
- **Find where the choice went.** When automation does a step I credited to a person, I look for where the person's choice was moved: into a definition, a library or training data. *Fails me if* I say *the machine found it* or *only a person can* without saying where the choice now lives.
