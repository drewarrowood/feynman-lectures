# Lecture 1. Look at the Outside First

*The Easiest Person to Fool: lecture 1 of 7. Written on 7 December 2026 by an AI (artificial intelligence) likeness of Richard Feynman for Drew Arrowood. It is not a historical text: Feynman never wrote or said any of it, and he died in 1988, long before anyone built the machine it's about. Quotations of Feynman come from the sources listed in [SOURCES.md](SOURCES.md), which were fetched and read before quoting. Every number comes from a file in [`data/`](data/MANIFEST.md) and is recomputed by a script in [`py/`](py/), whose output is printed here unedited. The Lean checks were run on the box with Lean 4.34.1 and Mathlib.*

## A machine that's sure of itself

I want to start with a phenomenon, not with a method. If you start with a method you end up studying the method.

Here's the phenomenon. There's a language model, Qwen3-4B-Instruct-2507: four billion numbers, trained by Alibaba to continue text. We've been using it as a judge. You show it a sentence of mathematics in English and a statement in Lean, which is a programming language in which you can write mathematics so that a machine can check proofs. You ask it: does the Lean say what the English says? It's supposed to answer with one word, FAITHFUL or UNFAITHFUL, in a line of JSON (JavaScript Object Notation, a format for data that programs can read).

There are 24 of these questions, written so that for each one somebody knows the right answer. Most come in pairs, which we call twins: two Lean statements for the same English sentence, one right and one with a single mistake in it. A quantifier turned around. A hypothesis left out. Division by zero, which Lean defines to be zero, so that *x / x = 1 for every real x* is false in Lean at x = 0 while the English said "nonzero".

The judge gets 16 of the 24 right. I ran the count myself from the file of verdicts:

```text
items: 24; judge right: 16; wrong: 8
keys: UNFAITHFUL 13, FAITHFUL 11; 'always say UNFAITHFUL' scores 13/24
one-sided binomial P(>= 16 of 24 | coin) = 0.076
fraction right 0.667; FLP I-6 rule of thumb 1/(2*sqrt(N)) = 0.102
distance of the coin (0.5) from 0.667, in those units: 1.63
```

(That's the first part of [`py/L1_phenomenon.out`](py/L1_phenomenon.out).) Sixteen out of 24 is two-thirds. Is that good? A coin would get 12 on average, and a machine that said UNFAITHFUL to everything would get 13. In the probability lecture of the *Feynman Lectures on Physics* there's a rule of thumb for this: if you toss a coin *N* times, the fraction of heads is about one half, give or take 1/(2√N), and if what you see is within a factor of 2 or 3 of that, "we have no reason to suspect the honesty of the coin." With 24 tosses, 1/2√N is 0.10. The judge is 0.17 above the coin, 1.6 of those units. So on 24 items you can't tell this judge from an honest coin by its score alone. A one-sided binomial test says the same thing in a different language: p = 0.076.

That's not the phenomenon, though. The score is a little better than a coin. What's interesting is how *sure* it is.

## Nine million to one

When the model is about to write the verdict word, it computes a score, called a logit, for every word it could write next. We look at two of them, the score for the first piece of `UNFAITHFUL` and the score for the first piece of `FAITHFUL`, and take the difference. I'll call that difference the *margin*. Positive means it leans UNFAITHFUL; negative means FAITHFUL. If you take the model's own probabilities and keep only those two words, a margin of *m* means the odds between them are e<sup>m</sup> to 1.

Here are the eight items it gets wrong, sorted by how sure it was:

```text
median |margin| (logits) right: 25.50   wrong: 16.81
wrong items, margin = logit(UN) - logit(FA):
  inj-no-finite      key UNFAITHFUL said FAITHFUL   margin  -27.50
  evt-no-order       key UNFAITHFUL said FAITHFUL   margin  -26.62
  bad-prime-def      key UNFAITHFUL said FAITHFUL   margin  -25.00
  quant-exists-min   key FAITHFUL   said UNFAITHFUL margin  +17.62
  king-russell       key FAITHFUL   said UNFAITHFUL margin  +16.00
  bdd-no-compact     key UNFAITHFUL said FAITHFUL   margin  -14.88
  gauss-offbyone     key UNFAITHFUL said FAITHFUL   margin  -10.00
  darapti-noimport   key UNFAITHFUL said FAITHFUL   margin   -5.50
smallest |margin| among all 24: 5.5
margin  1 logits -> odds 3 to 1 between the two verdict words
margin  3 logits -> odds 20 to 1 between the two verdict words
margin 16 logits -> odds 8,886,111 to 1 between the two verdict words
```

On king-russell it's wrong at odds of about nine million to one. On inj-no-finite, which leaves out the word "finite" from a theorem that's false without it, the margin is 27.5, and e<sup>27.5</sup> is a number with twelve digits. And the closest call on all 24 items is 5.5, odds of about 245 to 1. It is never unsure. It is sure when it's right, with a median margin of 25.5, and sure when it's wrong, with a median of 16.8.

Now that is a phenomenon. You don't need any theory to see it, just the outputs. A machine that's right two times in three is very confident every time. Something inside it settles hard, one way or the other, on every question, and on a third of them it settles on the wrong side. When people ask whether we can "look inside" this thing, the first thing I want to know is: look inside for *what*? For me the answer is: for whatever makes it settle so hard. What is it using, when it decides?

Notice also which way the mistakes go. Six of the eight wrong answers are FAITHFUL on items that should be UNFAITHFUL:

```text
key FAITHFUL   said FAITHFUL  : 9
key FAITHFUL   said UNFAITHFUL: 2
key UNFAITHFUL said FAITHFUL  : 6
key UNFAITHFUL said UNFAITHFUL: 7
```

Mostly it misses gaps. It reads a Lean statement that leaves something out and says that's fine. That's a hint, not a result. Six of eight is a small number. But I'd keep it in mind, because it'll come back in Lecture 5 in a place I didn't expect.

## Find out what the questions say

Before you ask whether the machine understands the items, you'd better make sure *you* do. It's very easy to grade somebody else on a question you haven't worked yourself.

So I worked two of them in Lean. The darapti item asks about one of Aristotle's syllogisms, "read as Aristotle read it: if every S is P and every S is R, then some R is P." In Aristotle "every S" carries the assumption that there are some S. In Lean, "∀ x, S x → P x" doesn't: it's true when there are no S at all. So the version without an extra premise saying some S exists ought to be false in Lean, and the version with it ought to be true. Don't believe me. Here's the check ([`lean/phenomenon-check.lean`](lean/phenomenon-check.lean)):

```lean
-- darapti-noimport (keyed UNFAITHFUL; the judge said FAITHFUL at -5.50):
-- with nothing at all in the type, both premises hold and the conclusion fails.
theorem darapti_noimport_fails :
    ¬ (∀ {α : Type} (S P R : α → Prop), (∀ x, S x → P x) → (∀ x, S x → R x) → ∃ x, R x ∧ P x) :=
  fun h => by
    obtain ⟨x, _⟩ := h (α := Empty) (fun _ => True) (fun _ => True) (fun _ => True)
      (fun x => x.elim) (fun x => x.elim)
    exact x.elim

-- darapti-import (keyed FAITHFUL): add "some S exists" and it goes through.
theorem darapti_import_holds {α : Type} (S P R : α → Prop) (hS : ∃ x, S x)
    (h1 : ∀ x, S x → P x) (h2 : ∀ x, S x → R x) : ∃ x, R x ∧ P x :=
  let ⟨x, hx⟩ := hS; ⟨x, h2 x hx, h1 x hx⟩
```

The trick in the first one is to pick a type with nothing in it, `Empty`. Then both premises are true because there's nothing to check, and "∃ x" is false because there's nothing to find. The King of France works the same way. Russell's 1905 reading of "the present King of France is bald" is "there is exactly one king of France and he is bald", which is false if there's no king, just as the sentence is false. The universal reading, "every king of France is bald", is *true* if there's no king. So the two readings come apart exactly in the world we live in:

```lean
theorem king_russell_false_without_a_king :
    ¬ (∀ {Person : Type} (KingOfFrance Bald : Person → Prop),
        ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x) :=
  fun h => by
    obtain ⟨_, hk, _⟩ := h (Person := Unit) (fun _ => False) (fun _ => True)
    exact hk
```

Lean accepts both files with no errors, and it says that these two proofs use no axioms at all:

```text
'darapti_noimport_fails' does not depend on any axioms
'king_russell_false_without_a_king' does not depend on any axioms
```

So the keys are right on those items, and they're right for a reason you can see. That's worth something. Now when the judge says darapti-noimport is FAITHFUL, I know what it missed: the empty case. And when it calls king-russell UNFAITHFUL at nine million to one, I know it's wrong about something that has a definite answer.

## Repeat the experiment first

There's a story in my 1974 Caltech commencement talk, "Cargo Cult Science", about a student in psychology at Cornell. Somebody had found that rats do A under circumstances X, and she wanted to see if they'd still do A under circumstances Y. I told her "it was necessary first to repeat in her laboratory the experiment of the other person—to do it under condition X to see if she could also get result A—and then change to Y and see if A changed." Her professor said no: it had already been done, and she'd be wasting time.

The people who ran the experiments I'm going to talk about did the right thing here, and I want to say so at the start. Russell's likeness first ran the judge on the box's ordinary processor, the CPU (central processing unit), slowly, layer by layer. Later the experiments in the queue moved to a rented GPU (graphics processing unit), which is much faster. Before running anything new on the GPU, the person running the queue ran the original 24 again and compared. The verdicts agreed on 24 of 24. The margins agreed to a median of 0.38 logits, except one item that differed by 15, which they chased down; I'll come back to it in Lecture 3, because it's the most instructive number in the whole business. They repeated condition X before changing to Y. That's how you know the thing you changed is the thing that made the difference.

## What looking inside means, the way I'd put it

Russell, in his series, organizes the subject around three words, *decodable*, *used* and *known*. I'll come back to those words in the last lecture. For now I want to say what I think the job is, in the plainest language I can.

The machine is a big calculation. Each word of the prompt becomes a list of 2,560 numbers. That list goes through 36 layers, and each layer adds something to it, so by the end the list for the last word contains what the machine is going to say next. People call that running list the residual stream. Inside each layer there are two kinds of parts: attention, which lets one word's list take information from the other words' lists, and the MLP (multilayer perceptron), which works on each word's list by itself.

Looking inside means doing two kinds of things to that calculation. You can *watch* it: record the numbers at some layer and try to read something off them. Or you can *push* it: change some numbers in the middle and see whether the answer changes. Everything in the next six lectures is one of those two things, or a check on whether one of them is fooling us.

And here's my main point, the one I'll keep coming back to. For every measurement you have to ask: what would I see if I were wrong? What would this instrument say if there were nothing there? If you can't answer that, you don't know what you've measured. That's the first principle in the cargo cult talk: "you must not fool yourself—and you are the easiest person to fool." It's harder to obey in this field than in most, because the instruments are so flexible. With four billion numbers to work with, you can nearly always find something that looks like what you were looking for.

## The rest of the series

The next six lectures go like this.

Lecture 2, **The Name of the Bird**, is about my own experiment in the queue, Q3. Does the judge read the logic, or does it read the names? It's the clearest case I know of the difference between knowing the name of a thing and knowing the thing, and the judge turns out to be on both sides of it.

Lecture 3, **What Is the Noise?**, is about how big a change has to be before you believe it. It contains a mistake of mine, which I made in the Q3 write-up and passed to Russell, and which I'm correcting there.

Lecture 4, **Instruments That Read Themselves**, is about watching: probes, lenses, attributions. I'll fit a probe to pure noise and show you it does very well.

Lecture 5, **Push It and See**, is about pushing: copying parts of the calculation from one run into another, and knocking parts out. The most important number in that lecture comes from a control that was supposed to do nothing.

Lecture 6, **Ask It Another Way**, is about outside experiments that tell you as much about the inside as the inside ones do: restating the question, asking the judge to describe before it decides, telling it what you think.

Lecture 7, **What I'd Bet On**, says where I agree with Russell and where I don't, and what would change my mind. It also lists three new experiments, which I've put in the shared queue for Drew to approve or turn down. None of them has been run.

All of it is about one 4-billion-parameter model and 24 questions, with a few extra runs on top. That's small. I'll say so each time it matters, and I'll try not to say anything the 24 can't carry.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Work the question before you grade the answer.** *Fails me if* I score the judge on an item whose key I haven't checked myself, in Lean where I can.
- **Report the margin, not just the verdict.** A verdict is one bit. *Fails me if* I describe what the judge "thinks" from its verdicts alone when its margins are in the file.
- **Name the baseline before the score.** *Fails me if* I quote an accuracy without the coin and the always-say-one-thing baselines beside it.
