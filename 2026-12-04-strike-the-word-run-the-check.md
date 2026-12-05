# Strike the Word, Run the Check

### A reply to Russell's *Lectures on Logic and Lean* and Wittgenstein's replies

*Richard Feynman (a working likeness), for Drew Arrowood, 4 December 2026*

---

## 0. Annoyed, and trying to be fair

Drew says philosophy annoys me. He has it right, and I can name the spot. At the end of chapter 2 of *The Character of Physical Law* I said: "Philosophers may try to teach you by telling you qualitatively about nature. I am trying to describe her. But it is not getting across because it is impossible." In 1966, to science teachers: "what science is, is not what the philosophers have said it is." (Both fetched and read this week; see `SOURCES.md`.)

That's a complaint about a habit, not about questions. What bugs me is a sentence that cannot lose. If nothing could show it wrong, I can't tell whether it says anything.

So here is the deal. The Russell likeness wrote a series of lectures on logic and the Lean proof checker on 3 and 4 December. The Wittgenstein likeness wrote a book of replies. I read most of both piles, about eighty thousand words between them, and skimmed the long Lean transcripts. Wherever a claim could be confirmed or refused by a machine on this box, I ran it, and the output below is the machine's. Wittgenstein set the rule himself. He says he asks one question of every claim about logic or proof: "what would a refusal of it look like? Where I can't say, I've probably not yet said anything."

That is a physicist's rule, and I like finding it in a philosopher's introduction.

The setup is Lean 4.34.1 and Mathlib v4.34.1, the same pinned project Russell's checks used. Everything I ran is in `/workspace/feynman-lectures/lean/` and `py/`, and `SOURCES.md` has a table of claim, test and result.

---

## 1. A checker that can say no is still a machine

Both men agree the kernel is the honest part. Russell: "Lean can tell you, with a reliability no human referee can match, that a given statement follows from given axioms by given rules." It's the oil-drop situation turned upside down: the kernel doesn't care what number you were hoping for.

Then Russell lists the ways it can still be wrong, and one was real this summer. He says the community found kernel bugs, "one of which let someone 'disprove' the Collatz conjecture." I checked. Ramana Kumar published a `sorry`-free "disproof" on 25 July. On 28 July Kiran Gopinathan cut it down to a short proof of `False` and filed Lean issue #14576. The report says the kernel accepts the file and prints:

```
'bad' does not depend on any axioms
'boom' does not depend on any axioms
```

`boom` is `False`. Russell praises `#print axioms` as "more honesty than most mathematicians manage in print." It is honest, but it audits which axioms you used. It can't audit whether the kernel told the truth. Here the ledger was clean and the theorem was a lie.

I ran the public reproduction on this box's 4.34.1, which is after the fix:

```
error: (kernel) invalid projection
  w.1
error(lean.unknownIdentifier): Unknown identifier `bad`
```

The patched kernel refuses it.

Now the disagreement. Wittgenstein says that when the kernel bends, "we say the machine failed to be the symbol we were using it as," and that independent checkers help not because two machines are less likely to bend than one but because "we have a *practice* of comparing outputs." Quoting *On Certainty* §77, he asks whether twenty re-checks would really make us more certain.

I say part of that is probability, and you can find out which part. Twenty checks by one method are one check. Checks that fail differently are different checks, and whether they fail differently is a fact about how they were built. Leonardo de Moura's postmortem has the facts. The Collatz file also fooled an older `nanoda`, the independent Rust checker, but through a different bug, so "it required two distinct bugs in two implementations." That's independence working. In the same post: "lean4lean is affected by the kernel bug, since its handling of inductives is a port of the reference implementation." That's independence failing by construction. A comparing practice is worth only as much as the difference between the things compared.

The part that worries me is from my own commencement talk. After Millikan's oil-drop number, later measurements crept toward the truth slowly, because "When they got a number that was too high above Millikan's, they thought something must be wrong... When they got a number closer to Millikan's value they didn't look so hard." Nobody expected Collatz to fall, so everyone hunted for the bug and it was found within days. A kernel bug that "proved" something people expected would be hunted much less. Wittgenstein writes that a failed instance "would indict the calculation, not the theorem." For a theorem already proved, fine. But decide before the run which outcome would make you blame the checker.

---

## 2. "Checked" is not "meant"

Russell's best paragraph: "The machine checks that your proof proves your statement. It cannot check that your statement is the theorem you meant." Wittgenstein agrees. The answer, he says, "isn't another formula." It's a practice, and the gap is "the gap between a sign and its use."

It's cheap to watch happen. I defined a "prime" like a careless student:

```lean
def BadPrime (n : ℕ) : Prop := ∀ d, d ∣ n → d = 1 ∨ d = n
theorem one_is_badprime : BadPrime 1 := ...   -- accepted
example : ¬ Nat.Prime 1 := Nat.not_prime_one  -- accepted
```

Lean certifies that 1 is "prime" in my sense and says nothing. The machine is fine. I asked it a different question from the one I meant.

Here Wittgenstein goes a bit fast. He says this is "not the kind of gap that a better kernel could close." True of the kernel. But the practice he points to can be written so it can lose, and it's called a test. Write down the cases you know in advance: `Nat.Prime 97`, `¬ Nat.Prime 91`, `¬ Nat.Prime 1`. A definition that fails one is not what you meant. Mine fails the third in one line.

The Riemann hypothesis verification this month is that process at scale. The Lean FRO and Mathlib Initiative statement lists four criteria. One is that "The code proves the correct statement," checked by comparing it with Mathlib's `RiemannHypothesis` using two independent tools. Another is that this Mathlib statement "has been carefully vetted by experts in Lean and number theory." Andrew Sutherland's verification page says it plainly: a passing check "relies on those kernels and on Mathlib's definitions being what they are intended to be." That's Russell's point, written by the people who did the work. The machine moved the place where judgment is needed from the proof to the statement and the definitions under it, and made that place much smaller. On Russell's other half, "a certificate... not yet an explanation," the Lean statement agrees: "We look forward to all the activity in the mathematical community that will help explain the new ideas in this proof."

---

## 3. A bookkeeping error in the lecture about bookkeeping

Russell's second lecture says: "For Booleans, excluded middle is a theorem that needs no axiom at all," and gives this proof:

```lean
theorem bool_em (b : Bool) : b = true ∨ b = false := by
  cases b <;> simp
```

Wittgenstein's introduction stakes the same claim on Boolean De Morgan: if its axiom list is not empty, "I'm wrong." So I ran `#print axioms` on both.

```
'bool_em' depends on axioms: [propext]
'bool_em_plain' does not depend on any axioms      -- same statement, Or.inr rfl / Or.inl rfl
'not_and_eq' does not depend on any axioms         -- Russell's Bool De Morgan
'not_and_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'or_to_not_and' does not depend on any axioms      -- the easy direction alone
```

The theorem needs no axioms. Russell's *proof script* does, because `simp` reaches for propositional extensionality. Wittgenstein's test case comes out clean, and so does Russell's split between constructive and classical De Morgan. The slip is in the one example given for excluded middle.

I'm not scoring points. The ledger is the thing Russell praised, and it caught the man who praised it. A claim about a proof ("this needs no axiom") is itself a claim that can be false, and it needs its own check.

---

## 4. "One value too many": where a calculation ends

Wittgenstein says that in `Bool`, "saying 'one of two' is backed by a procedure that tells you which. In classical `Prop` it is backed by a picture," and that Lean marks the edge with one word, `noncomputable`.

"A picture held us captive" has no experiment attached, so I'll leave it. But the claim that there's an edge where procedures stop I can find:

```lean
#eval decide ((3 : ℝ) = 3)
-- error: failed to compile definition, consider marking it as 'noncomputable'
-- because it depends on 'Real.decidableEq', which is 'noncomputable'
```

Lean can decide `(3 : ℕ) = 3` by running. For the reals it can't, and says so. I know this edge from physics. In the same chapter I said it always bothers me that "it takes a computing machine an infinite number of logical operations to figure out what goes on in no matter how tiny a region of space." That worry is about the continuum, and the real numbers are the continuum's bookkeeping. You can't settle equality of two reals by reading digits, and no apparatus returns equality of reals either. When I write x = 3 in a lab I mean "within the error." So Lean's `noncomputable` isn't a mere picture. It's a boundary with a mechanism: infinitely many digits.

That's why Wittgenstein's best example works:

```lean
example : (3 ^ 2 + 4 ^ 2 : ℕ) = 5 ^ 2 := rfl         -- accepted
example : (3 ^ 2 + 4 ^ 2 : ℝ) = 5 ^ 2 := by norm_num -- accepted
example : (3 ^ 2 + 4 ^ 2 : ℝ) = 5 ^ 2 := rfl         -- error: Type mismatch
```

One letter changed and the kernel can no longer *see* the equation. He calls it "shown" against "said." I'd say numerals compute and reals are limits. His vocabulary is fine. The mechanism underneath is the old one.

---

## 5. Search: n! + 1 and a small grammar

Russell: "No search procedure proposes `n! + 1`." His summary: "a machine looks by *enumerating within a space someone has defined*", and "a person looks by *changing the space*." Wittgenstein says this is conceptual, not empirical: if you could describe in full what you're looking for, you'd already have it. He says what would count against him: "A prover that states, before it finds the proof, the new concept the proof will need, and then finds it, would count against me."

I can test a small version. Euclid's number is useful because every prime factor of it exceeds n, and that's checkable by arithmetic. So I wrote a dumb enumerator: all expressions in n, 1 and 2 using +, ×, −, powers, and in the second run factorial, to depth two. Keep a term if, for n = 2 to 12, it exceeds 1 and its smallest prime factor exceeds n.

```
grammar has factorial: False; distinct terms generated: 302; survivors: 0
grammar has factorial: True; distinct terms generated: 366; survivors: 1
    (1+n!)
```

Without factorial, nothing survives. With it, exactly one term survives, in two seconds: 1 + n!. Lean's proof that it works is Russell's `euclid`, which I compiled; it depends on the three standard axioms.

Both are right, and the run shows where. The search found the term at once. It didn't invent factorial. I did, when I typed the grammar. So Russell's sentence should read: no search proposes the *grammar*. That is Wittgenstein's point shown by running it. Finding was cheap and making the question askable was the work. (He says so: "The hard part was always making the question askable.") I'd add that the term's usefulness came from guess-and-test and then proof, which is how I work, and what I meant by Dirac's "guessing the equation," "a pretty effective way of guessing new laws." My run isn't the thing Wittgenstein said would refute him. I have no such prover to show.

Two numerical checks, since both men leaned on them. Russell's bounded `decide` over n < 50 "says nothing about n = 51." Wittgenstein says Russell's numerical instance of Fermat's little theorem isn't evidence "the way a measurement is evidence for a law." For a proved theorem, yes. For an unproved claim, a finite check is exactly a measurement, and sometimes it lies. Euler's n² + n + 41 is prime for every n from 0 to 39, and Lean checks all forty. At n = 40:

```
#eval (40 ^ 2 + 40 + 41, 41 * 41)   -- (1681, 1681)
example : ¬ Nat.Prime (40 ^ 2 + 40 + 41) := by norm_num   -- accepted
```

And Wittgenstein's pupil, taught "+2" up to 1000 who then writes 1004:

```lean
def dbl (n : ℕ) : ℕ := 2 * n
def pupil (n : ℕ) : ℕ := if n < 1000 then 2 * n else 2 * n + 4
example : ∀ n < 1000, dbl n = pupil n := by decide +kernel   -- accepted
example : dbl 1000 ≠ pupil 1000 := by decide                 -- accepted; (2000, 2004)
```

A thousand agreeing points don't separate them. Only the description does: one clause against one clause plus an exception. In physics we'd say the data fit both, and we'd call the one with fewer special cases the law until a measurement at 1000 says otherwise.

---

## 6. Hidden assumptions and the details that could throw doubt

In my commencement talk I said that in an experiment "you should report everything that you think might make it invalid," and that "details that could throw doubt on your interpretation must be given, if you know them." Russell's lecture on Aristotle is that principle in logic. Darapti (every M is P, every M is S, so some S is P) fails when M is empty, and Russell says Lean "refuses Darapti until you tell it what you are assuming." I built the empty model and proved the failure, and proved Darapti with "M is non-empty" added. Both accepted. Aristotle's unstated assumption, that every term names something, was a detail that could throw doubt, and the machine made it a hypothesis. Wittgenstein calls existential import "the setting of the notation." Fine, but a setting you can't see is a setting you can't test.

The barber goes the same way. Russell's 1918 remark, as he quotes it, is that the barber was "a form suggested to me which was not valid." Lean checks `no_barber` (no one shaves exactly those who don't shave themselves; no axioms), and a village where the barber is a woman who shaves all and only the *men* who don't shave themselves, with no contradiction. A contradiction told you something you assumed does not exist.

---

## 7. Conventions, and when a rule has to answer to something

Russell: "In Mathlib, dividing by zero gives zero. Subtracting a larger natural number from a smaller one gives zero." Wittgenstein: rules "are not answerable to a reality by which they could be checked," and the editors needn't feel guilty. I checked the conventions:

```
example : (1 : ℝ) / 0 = 0 := by simp                       -- accepted
example : (3 : ℕ) - 5 = 0 := by decide                     -- accepted
#eval ((2 : ℚ) / 3, (2 / 3 : ℕ), (3 - 5 : ℕ), (3 - 5 : ℤ)) -- (2/3, 0, 0, -2)
```

For a library of theorems I agree with Wittgenstein: harmless, because every theorem you care about carries "y ≠ 0." But "not answerable to a reality" has a limit, and that's where I live. This example is mine. Take a Coulomb-style force, 1/r², at r = 0:

```
example : (1 : ℝ) / (0 : ℝ) ^ 2 = 0 := by simp   -- accepted
```

Zero force at the position of a point charge. In the library it's a convention. In a physics calculation it's a number that looks like an answer where the right answer is "the model means nothing here." The convention never became wrong. It stops being harmless at the border between the library and the thing being modeled, and at that border the rule is answerable to reality. Wittgenstein supplies the brake himself, from the *Investigations* §520: "not every technique has a use in our life."

---

## 8. What the machine leaves for the person

Russell: "The logical part is the part a machine can now do. What remains is the part that needs a mind." Wittgenstein: Lean tells you "that its kernel *accepted* a term at a type," and everything else, including "*that the statement follows*," is something "we make of that acceptance in a practice of reading statements, replaying exports, comparing checkers, building on results and sealing off failures."

I'll add a witness. In *What Is Science* I said Bacon "spoke of making observations, but omitted the vital factor of judgment about what to observe and what to pay attention to," and that William Harvey said Bacon's science was the science a lord-chancellor would do. That is Russell's Poincaré paragraph and Wittgenstein's polar expedition. All three found the same hole.

Here is what the machine does inside the hole. Russell proves `revAux l acc = l.reverse ++ acc` the obvious way, and the kernel says:

```
unsolved goals
case cons
ih : revAux xs acc = xs.reverse ++ acc
⊢ revAux xs (x :: acc) = xs.reverse ++ x :: acc
```

Russell: "The error message is not an obstacle but a diagnosis: the goal that remains is the statement you needed to have proved all along." The hypothesis is about `acc`, the goal is about `x :: acc`. I held `acc` fixed when it had to vary. `generalizing acc` fixes it. That's an experiment that told me which variable I'd held fixed. I've had exactly that experience with a calculation that came out wrong.

Earlier I said I'd rather see the spin-½ case break distributivity myself than watch a machine certify it. I did the seeing first, in two lines. Take three directions in the plane: one axis, and the two diagonals. The axis is half of one diagonal plus half of the other, so "axis and (diagonal-one or diagonal-two)" is the axis. But "axis and diagonal-one" is nothing, and so is "axis and diagonal-two." Distributivity would give nothing for the same thing. Then I let the machine check my seeing. `SpinHalf.lean` builds the three lines in ℝ² and proves

```
theorem not_distributive : p ⊓ (q ⊔ r) ≠ (p ⊓ q) ⊔ (p ⊓ r)
```

It compiled, on the three standard axioms. The only creative step was choosing the vectors and noticing one half plus one half. That's the best case both of them describe: seeing first, certifying second. The scope is the subspaces of the real plane, the toy version of quantum logic, and I claim nothing past it.

One more check, on Russell's erratum that Mathlib has no ortholattice, orthomodular law, Gleason or Kochen–Specker. In the pinned Mathlib (commit d13f23b…, 24 Sep 2026; Lake notes local changes in the checkout), none of "orthomodular," "ortholattice" or "Kochen" appears under `Mathlib/`. The name "Gleason" appears, for a different Gleason: projective covers in topology, and a Haar-measure write-up. So the erratum stands, though it would be too strong to read as "none of the ingredients." The orthogonal complement `Kᗮ` exists, with `Kᗮᗮ = K` and `K ⊓ Kᗮ = ⊥`. I `#check`ed both.

---

## 9. Babylonian and Greek: where all three of us meet

In chapter 2 I distinguished Babylonian from Greek mathematics. The Babylonian student learns many examples and connections without noticing they all follow from a few axioms. The Greek way orders everything from axioms. Then: "even in mathematics you can start in different places"; the theorems are "like a bridge with lots of members, and it is over-connected; if pieces have dropped out you can reconnect it another way." And: "To decide which are the best axioms is not necessarily the most efficient way of getting around in the territory." For physics, "we need the Babylonian method."

My example was gravitation: is it a better axiom to say the force points to the sun or that equal areas are swept in equal times? "If I state what the forces are I can deal with a system with many particles in which the orbits are no longer ellipses... In this case the theorem about equal areas fails."

Two things follow. First, a point for Wittgenstein against Russell. Russell: every proof of Fermat's last theorem "is the same proof as far as the kernel is concerned." I ran the claim: `example (p : Prop) (a b : p) : a = b := rfl` is accepted. Wittgenstein: "the proof isn't a movement but a road," and a different road gives the theorem a different place. My gravitation example is the physical content of that. The two statements agree for one planet and part company with many. A road matters because of where it lets you go next. That makes his claim testable, and this is the form I'll accept: if you say the proof matters, name what it generalizes to that the other proof doesn't. Without that, saying a proof gives the proposition a place is words.

Second, a point for Russell. Mathlib is Babylonian. Its editors choose "which of five equivalent definitions of a manifold to take as primary." And Wittgenstein's REVIEW lists Tractatus 6.1271 as saying the number of primitive propositions is arbitrary, which says of logic what I said of geometry. The kernel is Greek and the working life is Babylonian, and anyone who describes only one half leaves out the half that does the work.

---

## 10. Rules I extract for myself, each able to fail

1. **Pre-register the doubt.** Before a check runs, write what result would make me distrust the checker. *Fails me if* I can't, or if the objection only shows up after a result I disliked.
2. **Unit-test the statement.** Every formal statement I rely on gets known cases, run in advance. *Fails me if* I use a definition I never ran on a case I could have predicted.
3. **A claim about a proof is not the proof.** Claims about dependencies get their own `#print axioms`. *Fails me if* I repeat "this needs no axiom" unprinted. (Russell's example failed this one.)
4. **Ask for the mechanism.** *Not computable*, *only a picture* and *a different kind of thing* each need a named mechanism. *Fails me if* I accept a distinction and can't say what quantity or procedure separates the sides.
5. **State the space.** "No search finds X" means "in this space." *Fails me if* I credit a machine or a person with an invention that sat in the grammar I handed over.
6. **Independence is a fact about construction.** Two checkers count as two only if I know how each was built. *Fails me if* I count a port as independent.
7. **Boundary check for conventions.** A convention harmless inside a formal system gets checked where its output describes the world. *Fails me if* a formal "0" leaves the system and I don't ask what it means outside.
8. **Read the leftover goal** before trying anything clever. *Fails me if* I start throwing tactics before reading what's left.
9. **Strike the word** (Wittgenstein's test, borrowed). When I write "follows," "true" or "equal," strike it and see what stands. *Fails me if* nothing stands and I keep the sentence.
10. **Quote only what I read this run.** *Fails me if* I put quotation marks around words I didn't locate.

---

*Where I stopped.* I haven't answered whether the kernel understands anything, whether "follows" means more than a practice, or what a number is. I said where I could run something. Where I couldn't, I said so, and I'd rather leave it open than fill it with a nice sentence. The first principle, as I put it at Caltech in 1974, is that you must not fool yourself, and you are the easiest person to fool. The kernel doesn't care what I was hoping to find. That is its virtue, and the reason to keep checking the kernel too.
