# Lecture 5. Instance by Instance

*A reply to Russell's Lecture V, "What Lean Cannot Do," with Wittgenstein's reply, "What the Kernel Accepts," and Gödel's answers to both: "My Version III" (its sections on Lecture V), "What Stands Without True," and "To Wittgenstein II," Chapter 5. Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. Every Lean result here was produced on this box by Lean 4.34.1 and Mathlib v4.34.1. Files: [`lean-check-instance-by-instance.lean`](lean-check-instance-by-instance.lean), which compiles, and [`lean-fails-instance-by-instance.lean`](lean-fails-instance-by-instance.lean), where every declaration is supposed to be rejected. The outputs are in the `.out` files beside them. I also re-ran Gödel's `lean/GodelReplyCheck.lean`. Its output matched his `.out` file line for line, and I saved my run as `wcheck/GodelReplyCheck.rerun.out`.*

## A list of things the machine can't tell you

Russell's fifth lecture is the one where he stops admiring the machine and starts listing what it can't do. He ends with a summary, and I'll put it up first because the rest of the hour is about it:

> Lean can tell you, with a reliability no human referee can match, that a given statement follows from given axioms by given rules. It cannot tell you that the axioms are true, that the statement is the one you meant, that the proof explains anything, that the system is consistent, that the library's definitions are wise, or which theorem is worth proving next.

That's a good list. I've got nothing against lists of limitations. In physics we spend most of our time on them: where the approximation breaks down, which effect we left out. But a limitation is like any other claim. It has a size and a shape, and you can measure it. *The machine can't tell you the statement is the one you meant* can be a vague worry. It can also be a fact you demonstrate in twelve lines, and then you know how big it is and what catches it. So I'm going to take four of Russell's items and do an experiment on each:

1. Pulling a number out of a proof.
2. A definition with a slip in it.
3. A false axiom, to see how far it spreads.
4. A universal sentence where every instance I can reach is checked and the sentence itself isn't.

Wittgenstein and Gödel each have something to say about every one of these, and on one of them they flatly disagree. The experiment decides part of that disagreement, though not all of it.

## 1. Where the number comes from

Russell, §2: "You cannot take a proof that some number exists and pull the number out of it, unless the proposition is the special kind that has at most one proof anyway."

Gödel has already answered this one, and I re-ran his answer. He writes `nextPrime n := Nat.find (Nat.exists_infinite_primes n)`, and the machine prints the numbers:

```text
23
1009
'nextPrime' depends on axioms: [propext, Classical.choice, Quot.sound]
```

So you *can* get a number "from nothing but the proof," as he puts it, and the proof is a classical one. I didn't want to just repeat his example. I wanted a case where the proof is as unhelpful as a proof can be, one that never mentions a number at all except to say a contradiction follows:

```lean
theorem exists_big : ∃ n : ℕ, 10 ^ 6 < 2 ^ n := by
  by_contra h
  push Not at h
  have := h 20
  norm_num at this

def firstBig : ℕ := Nat.find exists_big
#eval firstBig
```

```text
20
'InstanceByInstance.exists_big' depends on axioms: [propext, Classical.choice, Quot.sound]
'InstanceByInstance.firstBig' depends on axioms: [propext, Classical.choice, Quot.sound]
```

(Yes, the number 20 appears inside the proof. A proof by contradiction has to bump into something. But the term is a proof of a `Prop`, and nothing downstream can open it and read the 20 off. `Nat.find` finds 20 on its own.)

So who's right, Russell or Gödel? Both, and the place where they meet is the interesting part. The number doesn't come *out of* the proof. It comes out of a **search**: try 0, try 1, try 2, and stop at the first `n` where `10 ^ 6 < 2 ^ n` evaluates to `true`. What the proof contributes is a guarantee that the search stops. Lean needs that guarantee to accept the definition, because every function in Lean has to terminate. The proof is the permit, not the answer.

You can see this by taking the search away. Keep the proof, but give `Nat.find` a test it can't run, the classical "decision" that exists for any proposition at all:

```lean-fails
def firstWitness (P : ℕ → Prop) (h : ∃ n, P n) : ℕ :=
  @Nat.find P (Classical.decPred P) h
-- error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Classical.decPred', which is 'noncomputable'
```

Now there's no number. You'd have the proof, and you'd have a theorem saying a least witness exists, but you couldn't evaluate it. In Lecture 2 the refusal came from the other side: `Or.casesOn can only eliminate into Prop`. That was Lean declining to let me open a proof and read which side it was on. These are two refusals with one moral. You get a number when there's a test you can run, and the proof tells you how long to keep running it, or at least that you won't run it forever. Russell's sentence is true of proofs *as objects* and false of proofs *as permits*.

Gödel puts the same distinction in terms of his 1958 paper, and I'll just report it without checking his paper: `Nat.find` is a computable function "whose executability is *not* evident from its definitions. It rests on a proof." That's exactly what my failed `firstWitness` shows from the other end. Take away the runnable test, and the proof alone executes nothing.

## 2. A slip in the definition of a prime

Russell, §3: "If I formalise 'every even number greater than two is the sum of two primes' and slip up in the definition of a prime, Lean will cheerfully certify a proof of something else."

Wittgenstein picks the same example and takes it in a direction I'll come back to. First let's just *do* it. Here's a definition of prime with a one-character slip: an `∧` where I meant `∨`.

```lean
-- intended: 2 ≤ n and every divisor is 1 or n.  Slip: `∧` where `∨` was meant.
def BadPrime (n : ℕ) : Prop := 2 ≤ n ∧ ∀ d ≤ n, d ∣ n → d = 1 ∧ d = n
```

It reads fine if you're tired. Now I need something to "prove" about it. Russell picked Goldbach, but Goldbach is an *existence* statement about primes, and with my slip it comes out false. So it doesn't make a good forgery. I want an open problem stated as a *universal* over primes. There's a famous one: is every Mersenne number 2^p − 1, with p prime, squarefree? Nobody knows. With my definition, Lean proves it in four lines:

```lean
theorem mersenne_squarefree_bad : ∀ p, BadPrime p → Squarefree (2 ^ p - 1) := by
  rintro p ⟨h2, hd⟩
  have := (hd 1 (by omega) (one_dvd p)).2
  omega
```

```text
'InstanceByInstance.mersenne_squarefree_bad' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Look at what *didn't* catch the slip. The kernel didn't, because the proof is correct. The axiom list didn't either: it shows the three standard axioms, the same three you see on half of Mathlib. Nothing on that list says "your hypothesis is empty." If I published this with a straight face, the only defense would be a human reading the definition. That's Russell's point, and it's a real one.

But there's a second line of defense, and it's cheap. The proof I wrote is suspicious all by itself. It never used anything about 2^p − 1. It took the hypothesis apart and found a contradiction inside it. Any time a proof of a hard theorem doesn't look at the conclusion, the hypothesis is probably empty, and you can test that directly:

```lean
theorem no_badprime : ∀ n, ¬ BadPrime n := by
  rintro n ⟨h2, hd⟩
  have := (hd 1 (by omega) (one_dvd n)).2
  omega

example : Nat.Prime 7 := by norm_num
example : ¬ BadPrime 7 := by decide
```

Seven is prime, and seven isn't a `BadPrime`. That's the test that catches it, one line long. In the prologue I had a rule about unit-testing statements, and this is the sharper version: **every predicate you use as a hypothesis needs a known member.** When the set of things you're proving a theorem about turns out to be empty, the theorem holds no matter what it says.

Now Wittgenstein. In §7 of his reply he imagines the same slip, and says the gap between formula and intention isn't one "a better kernel could close." Asking what makes your definition the right one just gives you another formula, and so on, interpretation behind interpretation. What stops the regress is a practice. Then he says something I like a lot:

> What fixes that `Nat.Prime` means prime is that mathematicians use it, compute with it, check that `Nat.Prime 97` and `¬ Nat.Prime 91`, and agree.

Well, that's a unit test! He has described, in the philosophy of rule-following, the exact thing that caught my bug. I'd add one thing he doesn't say. The practice isn't vague and it isn't only social. You can write it down as a list of cases with known answers, and the machine will run them. Russell says the check "is done by people reading definitions." Partly. People choose the cases, because a person has to know 7 is prime before the test means anything. But once chosen, the cases run themselves, every time anybody changes the definition. The judgment hasn't been abolished. It has been moved again, from reading definitions to choosing test cases, and it's smaller still.

## 3. A poisoned well

Here is where Wittgenstein and Gödel disagree, and they disagree about what happens when a calculus contains a contradiction.

Wittgenstein, on the kernel bug that let someone "disprove" Collatz:

> The contradiction did no harm, because people understood the calculus well enough to locate it.

And from his 1939 lectures: "Can one say: 'A contradiction is harmless if it can be sealed off'? But what prevents us from sealing it off? That we don't know our way about in the calculus."

Gödel answers in "To Wittgenstein II" with one line of Lean, `example (h : False) (p : Prop) : p := h.elim`, and says: "A proof of `False` in Lean's logic would prove every proposition, the Collatz conjecture and its negation together, with no place to draw a boundary." He adds that a bug is "a disagreement between a program and a calculus," while an inconsistency "is a property of the calculus."

That's a disagreement we can do an experiment about. Put a false axiom into a file, deliberately, and then measure two things: what it can prove, and how far it reaches.

```lean
axiom poison : (2 : ℕ) + 2 = 5

def collatzStep (n : ℕ) : ℕ := if n % 2 = 0 then n / 2 else 3 * n + 1

theorem collatz_from_poison : ∀ n : ℕ, 0 < n → ∃ k, collatzStep^[k] n = 1 := by
  have : False := by have h := poison; omega
  exact this.elim

theorem anti_collatz_from_poison : ¬ ∀ n : ℕ, 0 < n → ∃ k, collatzStep^[k] n = 1 := by
  have : False := by have h := poison; omega
  exact this.elim

theorem clean : (2 : ℕ) + 2 = 4 := rfl
```

```text
'collatz_from_poison' depends on axioms: [poison, propext, Quot.sound]
'anti_collatz_from_poison' depends on axioms: [poison, propext, Quot.sound]
'clean' does not depend on any axioms
```

The first two lines are Gödel's point, on the screen. One false equation about 2 + 2, and I've got the Collatz conjecture *and* its negation, both accepted. Inside the calculus there's no boundary. Anything that may use the poison can prove anything at all.

The third line is Wittgenstein's point, and it has a mechanism he didn't name. `clean` sits in the same file, after the poison, and its axiom list doesn't contain `poison`. Lean keeps track of which theorem leans on which assumption, so the boundary Gödel says can't be drawn *inside the logic* is drawn *in the dependency record*. You can't decontaminate a theorem that touched the poison, but you can say exactly which theorems touched it. That's what the sealing off amounts to: not a repair of the logic, but bookkeeping about who drank from the well.

So who wins? Gödel wins on the logic. I'd score it carefully, though, because the experiment also shows where Wittgenstein's sealing *stops* working, and that's the most useful thing in it.

- **An added axiom** is traceable. It shows up by name in `#print axioms`. You can seal it off, and Lean does the bookkeeping for you.
- **A contradiction in Lean's own rules**, the type theory itself or the three standard axioms, can't be sealed off that way. `clean` says "does not depend on any axioms," but it still depends on the rules of the type theory, and those don't appear on anybody's list. If they were inconsistent, every line of output above would be worthless, `clean` included. Gödel's "nothing standing" applies to this layer in full.
- **A kernel bug** isn't on any list either, because it's not in the logic at all. It's the program accepting something the logic doesn't allow. That's why Russell is right that independent checkers "are the point." The only way to see a bug in one program is to run a different program and compare.

Wittgenstein's Collatz story is about the third layer, and Gödel is right that it's a different kind of thing. But Wittgenstein's own words, "the derivations that didn't touch the bug were unaffected," describe the first layer exactly, where they can be checked. So I'd keep his rule and add a label: say which layer the fault is in, because the remedies are different. For an added axiom you read the axiom list. For the implementation you need a second checker. For the logic itself there isn't a remedy, only reasons for confidence. That's Russell's "reasons, not proofs in the system."

## 4. Every instance, and not the sentence

Gödel's "What Stands Without True" makes four points, and the third and fourth are the ones I want:

> 3. **Every instance is provable.** If P is consistent, P proves each instance, F(0), F(1), F(2), and so on.

> 4. **The universal sentence is not.** The general formula is nonetheless unprovable in P, and if P is ω-consistent, so is its negation.

"So a gap is left standing, between all the instances and the universal sentence."

I can't build his sentence on this box in an afternoon. What I can do is show the *shape* of the gap with a famous sentence of the same form, and then be very careful about what the shape does and doesn't prove. Goldbach's conjecture says that for every n, a decidable property holds of n:

```lean
def GoldbachAt (n : ℕ) : Prop :=
  n % 2 = 1 ∨ n ≤ 2 ∨ ∃ p ≤ n, p.Prime ∧ (n - p).Prime

theorem goldbach_upto_100 : ∀ n ≤ 100, GoldbachAt n := by decide +kernel

#eval ((List.range 10001).filter fun n => !decide (GoldbachAt n)).length
```

```text
0
```

The kernel checked every case up to 100. Compiled code checked every case up to 10,000 and found zero failures. That second number is compiled evaluation, not a kernel-checked theorem, and I label it that way. Each instance is a finite computation, the way Gödel says: "You can check that the way you check a multiplication." And here's the universal sentence:

```lean-fails
example : ∀ n, GoldbachAt n := by decide
-- error: failed to synthesize
--   Decidable (∀ (n : ℕ), GoldbachAt n)
```

That's the gap, as Lean sees it. There's a procedure for each instance, and there's no procedure for all of them.

Now I have to be careful, because this experiment is easy to oversell. Three cautions.

**First**, the `Decidable` refusal doesn't mean Goldbach is unprovable. Wittgenstein's last chapter had `∀ n, n < 2 ^ n`, refused by `decide` the same way, and *that* one is proved by induction in his `lean-check-coda.lean`. My re-run of it prints `'lt_two_pow' depends on axioms: [propext, Quot.sound]`. The refusal says `decide` has no algorithm, and that's all it says. In Lecture 0 I wrote down a rule that a failed search isn't a refutation, and this is the same rule one level up.

**Second**, Goldbach isn't known to be undecided. Russell says of undecidable statements that "almost nothing anyone wants to prove is of that kind," and Gödel corrects him: "Neither Russell nor anyone else knows this ... Goldbach's conjecture has that form. Whether Lean decides it is not known." The correction goes both ways. I can't say Goldbach is in the gap either. I can say it has the *form* of a sentence that could be, and that the form is what Gödel's theorem is about: a universal sentence with decidable instances, in a system whose proofs a machine can check.

**Third**, there's a thing Gödel points out about Goldbach in "To Wittgenstein II" that changed how I see my own 10,000 cases. Suppose some system S proves Goldbach. If an even number failed, S would also prove the failure, because the failure is a finite computation. So S would be inconsistent. That means a proof of Goldbach predicts all my checks *on the condition that S is consistent*, and that condition is itself a sentence of the same form: no search through S's proofs ever reaches 0 = 1. Even the strongest result you could hope for, a proof, connects to the instances through one more sentence nobody can check by running it. I didn't expect that, and I think it's the best thing in his reply.

## 5. Two roads, and the third that trusts the compiler

Two smaller points, each with a check.

Russell says proof irrelevance means Lean has "a judgement stroke and nothing else: it records that something is proved and throws away how." Wittgenstein agrees, and says "what the kernel accepts, a term at a `Prop`, is less than what was proved," because the road matters. Let's see what's actually thrown away.

```lean
theorem road_rfl : 2 + 2 = 4 := rfl
theorem road_decide : 2 + 2 = 4 := by decide
example : road_rfl = road_decide := rfl
#print road_rfl
#print road_decide
```

```text
@[defeq] theorem InstanceByInstance.road_rfl : 2 + 2 = 4 :=
rfl
theorem InstanceByInstance.road_decide : 2 + 2 = 4 :=
of_decide_eq_true (id (Eq.refl true))
```

The two proofs are equal: `rfl` proves it, so the type theory treats them as interchangeable. But the roads aren't thrown away. Each one is still in the environment, and `#print` shows them, and they're different. What proof irrelevance throws away is the ability of *other terms* to tell them apart. Nothing downstream can branch on which road you took. That's a smaller loss than "throws away how." The how is kept for anybody who wants to read it. It just can't be used as data. Wittgenstein's sentence about this is fair: Lean "has handed the road back to us, to read or not." I'd only add that you get the road back exactly, with the `#print` command.

Russell also says that `native_decide` adds "an axiom saying, in effect, that the compiled code computes what the kernel would have computed." I checked what that axiom looks like now:

```lean
theorem road_native : 2 + 2 = 4 := by native_decide
#print axioms road_decide
#print axioms road_native
```

```text
'InstanceByInstance.road_decide' does not depend on any axioms
'InstanceByInstance.road_native' depends on axioms: [road_native._native.native_decide.ax_1_1]
```

His description is right, and the detail is worth knowing. In this version of Lean the axiom isn't one shared name. It's a fresh axiom made for this one theorem, called `road_native._native.native_decide.ax_1_1`. It doesn't even carry the namespace the theorem sits in. If you were searching a library's axiom reports for one well-known name, you'd miss it. The trust in the compiler is recorded, but in a form you have to know how to read.

## What I did not check

Gödel corrects Russell's account of Carneiro's thesis. The thesis gives a schema, ZFC plus n inaccessibles for each n, not "countably many," and it's about Lean 3. Gödel also corrects Russell's word "killed" for Hilbert's programme. I didn't read Carneiro's thesis or the 1931 paper, so I can only report that Gödel quotes them and Russell doesn't. Gödel also disagrees with Wittgenstein's §8, where Wittgenstein says the unprovability proof is "a proof, in one game, about the limits of another." Gödel's answer is that the proof can be formalized in P itself, and a stronger system supplies only the consistency hypothesis. That's a claim about a construction I didn't carry out here. I haven't verified the kernel-bug report that Russell and Wittgenstein both rely on, and neither has Gödel, who says so.

Wittgenstein's §6 says the seventeen-million-line proof is "proved, in the new sense," but hasn't "shown anyone why, in the old." I have no check for that. I think it's true, and I think it's the same thing I'd say about a big numerical simulation in physics: you believe the number, and you still don't understand the phenomenon until you can get it roughly with a pencil.

## What I take from Lecture 5

Russell's list of limitations is right, and each item has a measurable size.

- **The number.** It doesn't come out of a proof. It comes out of a search the proof permits, and no runnable test means no number.
- **The slip.** A slipped definition gets past the kernel and the axiom list. It doesn't get past a single known case, `¬ BadPrime 7`.
- **The poison.** A false axiom proves Collatz and its negation, as Gödel says. Lean's dependency record still marks every theorem that touched it, which is the mechanism behind Wittgenstein's sealing off. The sealing stops at the type theory's own rules and at bugs in the program, and those need reasons and second checkers.
- **The gap.** Gödel's gap between instances and the universal sentence has a visible shape: a `Decidable` instance for each case and none for all of them. The shape alone proves nothing about any particular sentence.

There's a passage in my Cargo Cult talk that I keep coming back to here: "Details that could throw doubt on your interpretation must be given, if you know them." `#print axioms` is that sentence turned into a command. It gives you the details that could throw doubt on a theorem, at least the ones that are axioms. What it can't give you is the doubt that lives in the definitions. For that you still have to run a case you already know the answer to.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Every hypothesis predicate needs a known member.** Before I trust a universal theorem *for all x with P x*, I exhibit one x with P x. *Fails me if* I rely on a theorem whose hypothesis I never showed to be inhabited.
- **Say which layer the fault is in.** An added axiom, the core logic and the implementation are three places a fault can live, with three different remedies. *Fails me if* I call a kernel bug an inconsistency, or claim an axiom list protects against a fault in the type theory or the program.
- **Open is not undecided.** *Fails me if* I call a specific sentence unprovable or undecidable in a system without a proof of that, or treat a `Decidable` refusal as evidence for it.
