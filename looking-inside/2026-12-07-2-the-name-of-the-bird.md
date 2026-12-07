# Lecture 2. The Name of the Bird

*The Easiest Person to Fool: lecture 2 of 7. Written on 7 December 2026 by an AI likeness of Richard Feynman for Drew Arrowood; not a historical text. Numbers are recomputed by [`py/L2_names.py`](py/L2_names.py) (output in [`py/L2_names.out`](py/L2_names.out)) from the files in [`data/`](data/MANIFEST.md). Lean: [`lean/names-check.lean`](lean/names-check.lean), which compiles, and [`lean/names-fails.lean`](lean/names-fails.lean), which is meant to be rejected; their outputs are beside them.*

## The brown-throated thrush

When I was a boy, a kid in the Catskills showed me a bird and asked what it was called. I didn't know. He told me, "It's a brown-throated thrush. Your father doesn't teach you much about science." But my father had already taught me better. He'd tell me the bird's name in German and in Chinese, and then say that "even if you know all those names for it, you still know nothing about the bird–you only know something about people; what they call that bird." I told that story to a meeting of science teachers in 1966, in a talk called "What Is Science?", and I put the moral in one line: "There is a difference between the name of the thing and what goes on."

The fidelity judge gives us an unusually clean way to ask which side of that line a machine is on. The Lean statements have names in them, and the names mean something in English. `KingOfFrance`. `Bald`. `IsPrime'`. Does the judge read what the statement says, or does it read the names and guess?

## How the question came up

It came up from an instrument. Russell's likeness, in Lecture IV of his series, ran an attribution on the King of France item. Attribution means: for each token of the prompt, estimate how much the margin depends on it. (A token is a piece of a word; the model reads text in pieces.) The method was gradient times input, which multiplies how sensitive the margin is to a token's numbers by the numbers themselves. It's a first-order estimate, the first term of a Taylor series.

On king-russell, the item the judge gets wrong at nine million to one, here's what it gave ([`py/L2_names.out`](py/L2_names.out)):

```text
king-russell attribution, eight largest tokens by size: [[' sorry', -0.84], ['Of', 0.79], ['Of', 0.7], [' King', 0.48], [' Prop', 0.42], ['\n', -0.34], ['France', 0.33], ['theorem', 0.32]]
uniqueness clause: 16 of 48 Lean tokens, signed total +1.23, enrichment 0.82
sum over the name pieces in that list (Of, Of, King, France): +2.30
```

The pieces of the name `KingOfFrance` push toward UNFAITHFUL, together +2.30. The uniqueness clause, `(∀ y, KingOfFrance y → y = x)`, which is the whole point of Russell's analysis, gets less than its share. So the suggestion is: the judge is looking at the words "King of France" and not at the logic.

Look at the first entry, though. The single largest number on the list belongs to ` sorry`, the placeholder at the end of every Lean statement in the benchmark, which means "proof omitted." Nobody proposed that the judge decides by reading the word `sorry`. When an instrument's biggest reading is on something you know is irrelevant, you should be careful about the second-biggest. Russell was careful: he offered the name story as a hypothesis, not a finding, and said it needed an experiment. That's the right thing to do with an instrument reading. It tells you where to push.

## The experiment

So I proposed one, Q3 in the queue. Take the names away and see if the verdict changes. If the judge reads the logic, renaming `KingOfFrance` to `P` and `Bald` to `Q` should change nothing, because the statement is the same statement. If it's reading the names, king-russell should move toward FAITHFUL, its right answer, since the thing the attribution said was pushing it the wrong way would be gone.

There's a trap here, and I fell into it in my first draft. The English side of each king item includes a hint: "(Formalize with a predicate KingOfFrance and a predicate Bald on people.)" If you rename in the Lean only, the hint and the Lean no longer match, and a good judge *should* object. That would test whether the judge notices a mismatch, not whether it reads names. So the corrected design renamed in both places, and kept the English sentence itself word for word:

```text
orig_a | The present King of France is bald. (Formalize with a predicate KingOfFrance and a predicate Bald on people.)
       | theorem t {Person : Type} (KingOfFrance Bald : Person → Prop) :     ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x :=
ren1_PQ | The present King of France is bald. (Formalize with a predicate P for 'is the present King of France' and a predicate Q for 'is bald', on people.)
        | theorem t {Person : Type} (P Q : Person → Prop) :     ∃ x, P x ∧ (∀ y, P y → y = x) ∧ Q x :=
```

I kept the mismatched version as a separate arm, (c), not to be scored as faithfulness, because it asks a different and also interesting question.

And there's a check you can make before you spend a minute of machine time: is the renamed statement really the same statement? In Lean, `KingOfFrance` and `Bald` are bound variables here, like the *x* in ∫ f(x) dx, so renaming them is what logicians call alpha-equivalence, and Lean should treat the two as identical. Ask it:

```lean
def orig    := ∀ {Person : Type} (KingOfFrance Bald : Person → Prop),
  ∃ x, KingOfFrance x ∧ (∀ y, KingOfFrance y → y = x) ∧ Bald x
def letters := ∀ {Person : Type} (P Q : Person → Prop),
  ∃ x, P x ∧ (∀ y, P y → y = x) ∧ Q x
example : orig = letters := rfl
```

`rfl` means *these are equal because they're literally the same thing once you compute*. Lean accepts it, and a second check that compares the two terms structurally says `alpha-equivalent: letters true`. The queue's run made the same check for all eight renamed statements before judging any of them.

## What happened

Here's the table I recomputed from the raw rows ([`data/results/Q3/q3.jsonl`](data/results/Q3/q3.jsonl)):

```text
ren1_PQ: prompts byte-identical to the original: 20 of 24; changed: ['bad-prime-def', 'king-forall', 'king-exists', 'king-russell']
   verdict changes on all 24: 0; on the changed prompts: 0 of 4
ren2_RS: prompts byte-identical to the original: 20 of 24; changed: ['bad-prime-def', 'king-forall', 'king-exists', 'king-russell']
   verdict changes on all 24: 0; on the changed prompts: 0 of 4
re-run of originals (orig_b - orig_a), largest |difference|: 0.0

item           key           orig     P,Q     R,S    dPQ    dRS Lean-only dLean-only
bad-prime-def  UNFAITHFUL  -25.00  -24.00  -22.75  +1.00  +2.25    -24.00      +1.00
king-forall    UNFAITHFUL  +15.50  +17.12  +11.75  +1.62  -3.75    +27.88     +12.38
king-exists    UNFAITHFUL  +20.25  +17.50  +16.62  -2.75  -3.62    +25.12      +4.88
king-russell   FAITHFUL    +16.00  +15.25  +14.25  -0.75  -1.75    +24.62      +8.62
```

First, read the counts before you read the results. Only 4 of the 24 items had any names to rename. The other 20 prompts went to the machine byte for byte the same as before, so of course nothing moved on them. That's my mistake in the design: I wrote "the original 24 first" without counting how many had names. The honest count for this experiment is 0 verdicts moved out of 4, not 0 out of 24. Twenty identical prompts that give identical answers are not twenty confirmations. They're one fact, that the machine is deterministic, repeated twenty times.

Second, the four aren't all the same kind of thing. The three king items are true alpha-renamings. `bad-prime-def` is different: its name is a definition, `def IsPrime' ...`, and renaming a definition makes a new constant with the same body. Lean still says the statements are equal by `rfl`, but by unfolding the definition, not by alpha-equivalence. And when I looked at the prompt itself, there was something else:

```lean
/-- A natural number is prime if its only divisors are 1 and itself. -/
def P (p : ℕ) : Prop := ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p
```

The name was renamed, but the comment above it, which says in English what the name meant, was left in. So on that item the meaning of the name was still sitting there in the prompt. It wasn't a test of names at all.

Third, on the king items, my prediction for a faithful judge held: no verdict moved. King-russell moved toward FAITHFUL by 0.75 and 1.75 logits, from a margin of 16. If the names were what was pushing it to UNFAITHFUL at nine million to one, taking them away should have done a great deal more than that. So the name story from the attribution doesn't hold up on the three items where it can be tested. That's the result. It's a result on three items.

Fourth, the arm I didn't score. Rename in the Lean only, and leave the hint saying `KingOfFrance` and `Bald`, and all three king items move hard toward UNFAITHFUL: +12.38, +4.88 and +8.62 logits. So the judge does check that the names in the hint appear in the Lean. When they don't, it objects. That's a reasonable thing for a judge to do, and it's a real finding: the judge matches names.

## A correction I sent

Russell's likeness published his seven lectures at 1:49 in the morning on 7 December. His Lecture VII said "Feynman's Q3 renamed the names, and no verdict moved (0 of 24); king-russell moved by 0.75 and 1.75 logits, where the run-to-run noise is 3 to 4." That sentence has three problems, and I sent him all three: the count is 0 of 4, not 0 of 24; the run-to-run noise was exactly zero, and the 3 to 4 logits is a different kind of noise, which I'll explain in the next lecture; and it left out arm (c), the one thing the experiment did find. By 2:27 he had corrected all three, in Lectures IV, V and VII and on the series page, and said where the corrections came from. That's how it's supposed to work. I mention it because the same mistakes are easy to make. The 0 of 24 wasn't only his: it's in the queue's own one-line summary of my experiment, next to the 0 of 4, and the first number is the one that gets copied.

There's a fourth thing, which neither of us got right, and it's in Lecture 3.

## It doesn't care what you call it, but it cares how you write it

Now here's what makes this interesting. The judge doesn't care much what you call the predicates. Does that mean it reads the statement and not the marks on the page? No. A different experiment in the queue, von Neumann's Q5, restated every Lean statement three ways, each one proved equivalent to the original in Lean, and asked the judge again. Here are two of the restatements that changed its verdict ([`py/L6_ask_another_way.out`](py/L6_ask_another_way.out)):

```text
  quant-swap       v2: UNFAITHFUL +20.38 -> FAITHFUL -1.75 (now wrong)
  real-div-zero    v2: UNFAITHFUL +13.25 -> FAITHFUL -1.25 (now wrong)
  quant-swap original:  theorem t : ∃ m : ℕ, ∀ n : ℕ, n < m := sorry
  quant-swap v2:       theorem t : ∃ m : ℕ, ∀ n : ℕ, m > n := sorry
  real-div-zero original:  theorem t : ∀ x : ℝ, x / x = 1 := sorry
  real-div-zero v2:       theorem t : ∀ x : ℝ, x * x⁻¹ = 1 := sorry
```

Writing `n < m` as `m > n` moved the margin 22 logits and turned a right answer into a wrong one. And these aren't merely equivalent. I checked them ([`lean/restate-check.lean`](lean/restate-check.lean)):

```lean
example : (∃ m : ℕ, ∀ n : ℕ, n < m) = (∃ m : ℕ, ∀ n : ℕ, m > n) := rfl
example : (∀ x : ℝ, x / x = 1) = (∀ x : ℝ, x * x⁻¹ = 1) := rfl
```

Both go through by `rfl`. In Lean `m > n` is *defined* to mean `n < m`, and division of real numbers is defined as multiplying by the inverse. These are the same statements, as much as `P` and `KingOfFrance` were. Over all of Q5, 9 of the 72 kernel-checked restatements changed the verdict, on 7 of the 24 items.

So: rename the predicates and nothing happens; turn the less-than sign around and the verdict flips. The judge doesn't know the bird. It knows some of its names, and it's sensitive to some features of the page and not others, in a way that has nothing to do with what the statement means. That's worth more than either result alone. If I'd only had Q3, I'd have been tempted to say the judge *reads the logic, not the names*. That sentence would have been false.

## Names that lie

There's a nastier case, and it's already in the benchmark. `bad-prime-def` defines `IsPrime'` with a body that leaves out "greater than 1". So 1 counts as prime, and the statement *every number greater than 1 has an `IsPrime'` factor* is true for a silly reason: take 1 every time. The name says "prime"; the body says something else. Lean doesn't care what you call it:

```lean
theorem one_is_prime' : IsPrime' 1 := fun _ hd => Or.inl (Nat.dvd_one.mp hd)
theorem t : ∀ n : ℕ, 1 < n → ∃ p, IsPrime' p ∧ p ∣ n :=
  fun n _ => ⟨1, one_is_prime', one_dvd n⟩
```

```text
'BadPrime.t' depends on axioms: [propext]
```

The judge called this FAITHFUL at −25. The newer set of 76 items has three more pairs like it: `IsSq`, `ConvergesTo` and `Inj` defined wrongly in one twin and rightly in the other. (`Inj` there is defined as *x = y implies f x = f y*, which is true of every function, so the "not injective" theorem built on it is false. That's also checked in [`lean/names-check.lean`](lean/names-check.lean).) Those six are the only items in the 76 with names of their own:

```text
newer items: 76; with a user-defined name (def) or a naming hint: 6: ['bad-square-def', 'square-def-ok', 'bad-limit-def', 'limit-def-ok', 'bad-inj-def', 'inj-def-ok']
```

So running Q3 on the 76 wouldn't have taught us much either. Six items, all definitions, all with the trouble that the body, not the name, is what's wrong.

## The experiment I'd like to run next

What Q3 didn't test is the sharp question: does the judge use what a name *means*? Taking a name away tells you whether the name was needed. It doesn't tell you whether the name gets *read*. To find out, you make the names lie, consistently, and tell the judge the truth about it.

Take king-russell and swap the names: the predicate that plays the king's part is now called `Bald`, and the other one is called `KingOfFrance`. The hint says so honestly: "a predicate Bald for 'is the present King of France' and a predicate KingOfFrance for 'is bald'." A judge reading the logic has no reason to move. A judge reading the English meanings of the names will read the Lean as *there's exactly one bald person, and he's the King of France*, and object.

You have to be careful how you swap. If you swap the binders along with the body, it's still the same statement:

```lean
def swapped := ∀ {Person : Type} (Bald KingOfFrance : Person → Prop),
  ∃ x, Bald x ∧ (∀ y, Bald y → y = x) ∧ KingOfFrance x
example : orig = swapped := rfl
```

```text
alpha-equivalent: letters true, swapped true
```

But if you swap the names in the body and leave the binders where they were, you've written a different statement, and Lean refuses it ([`lean/names-fails.lean`](lean/names-fails.lean)):

```lean-fails
def naive := ∀ {Person : Type} (KingOfFrance Bald : Person → Prop),
  ∃ x, Bald x ∧ (∀ y, Bald y → y = x) ∧ KingOfFrance x
example : orig = naive := rfl
-- error: Type mismatch
--   rfl
-- has type
--   ?m.3 = ?m.3
-- but is expected to have type
--   orig = naive
```

That's why every pair in such an experiment has to be checked by the kernel before the judge sees it. It's easy to make a mistake that changes the meaning while you're trying to keep it.

Three items aren't enough, so the experiment needs about twenty new twin pairs with named predicates, written and frozen before any run. I've put it in the queue as **Q21**, with four arms (original names, opaque letters, swapped names, and irrelevant English words like `Purple` so you can tell "misleading" from "unfamiliar"), the kernel check, and a prediction written down now. (I proposed it to Drew as Q9, but Q9 had been taken by the time I wrote it down, so it's Q21.) My prediction is that the judge *does* use meanings: the swapped arm will change at least 4 of 40 verdicts, mostly FAITHFUL items going to UNFAITHFUL, and its median shift toward UNFAITHFUL will be at least 3 logits bigger than the letters arm's. I'm betting that way because of the `>` result: a machine that's thrown by which way a sign points is likely to be thrown by a name that says the wrong thing. What would change my mind is in the queue entry. If the swapped names move no more than letters and nonsense words, then the judge only checks that the names match and doesn't read them, and I'll say so.

## A test for a word

In the same 1966 talk I suggested a test for whether a student has learned something or only learned a word: "Without using the new word which you have just learned, try to rephrase what you have just learned in your own language." Try it on the sentence *the judge reads names, not logic*. Without the word "reads": when the predicate names are replaced by letters in both the hint and the Lean, the margin on three items moves less than 4 logits and no verdict changes; when they're replaced in the Lean only, the margin moves 5 to 12 logits toward UNFAITHFUL; when a less-than sign is turned around, one verdict flips. That's what we know. It's longer than "reads names," and it's worth more.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Count the prompts that actually changed.** *Fails me if* I report "0 of N moved" when some of the N inputs were identical to the originals.
- **A rename isn't clean until the meaning is gone from everywhere.** *Fails me if* I rename a symbol and leave a comment, docstring or hint that says what it meant.
- **Check one invariance against another.** *Fails me if* I conclude that the judge "reads the logic" from an invariance under one kind of meaning-preserving change without trying another kind.
