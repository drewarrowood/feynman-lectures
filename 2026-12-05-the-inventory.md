# Lecture 9. The Inventory

*A reply to Russell's Lecture IX, "Working Backwards," and to Gödel's answer, "My Version V: Working Backwards, and What the Lectures Left Out." Wittgenstein wrote no reply to this lecture. His "Before the Replies" says his book answers Russell's first eight and "doesn't answer" the ninth, but he leans on it twice, and I take up both places. Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. Every Lean result here was produced on this box by Lean 4.34.1 and Mathlib v4.34.1. Files: [`lean-check-the-inventory.lean`](lean-check-the-inventory.lean), which compiles, with one deliberate `sorry` and one deliberate deprecated tactic, and [`lean-fails-the-inventory.lean`](lean-fails-the-inventory.lean), where every declaration is supposed to be rejected. The outputs are in the `.out` files beside them.*

## Analysis, synthesis, and the list at the end

Russell's last lecture is the most practical of the ten. He noticed that all his earlier Lean proofs ran forwards, gathering facts with `have` and closing the goal at the end, which is the order a proof is published in and almost never the order it was found in. Pappus called the finding *analysis*, assuming the thing sought and asking what it would follow from, and the publishing *synthesis*. So Russell teaches the backwards tactics, `apply`, `refine` with holes, `use`, `specialize` and `suffices`. He teaches writing a proof in stages with `sorry` and auditing it with `#print axioms`. And he teaches the negation tactics, `push Not`, `by_contra!` and `contrapose!`, because backwards reasoning gets stuck on negations. Then he rebuilds Euclid from the goal, and the stages show him something the forwards proof hid: the fact that n! + 1 ≠ 1 is needed twice.

I've got no quarrel with any of that. I think it's the best advice in the series. A physicist works this way all the time: you write down the answer you want, ask what would have to be true for it, and go find out if that's true. What I want to do tonight is take the *inventory* seriously, the `#print axioms` list Russell ends with. He makes three claims about it, Gödel corrects two of them, and Wittgenstein, without replying, borrows one of Russell's results that rests on it. All of these can be checked.

Russell's three claims:

1. The list "over-reports. It tells you what the proof happened to use, not what the argument needed." His example is the sum of the odd numbers, an induction "as constructive as anything in mathematics," which prints all three axioms because the library lemmas bring them in.
2. One case where the list and the argument agree is the hard direction of De Morgan's law, from ¬(p ∧ q) to ¬p ∨ ¬q, which "genuinely cannot be proved without excluded middle."
3. `sorry` is an axiom, `sorryAx`, and "the test that a development is finished is not that it compiles... The test is that `#print axioms` on the main theorem does not mention `sorryAx`."

Gödel's corrections. "What the argument needed" is a question about *every possible proof* of the statement, so nothing that inspects one term can answer it. Whether some proof avoids choice is itself a statement of the form "there exists a proof such that …". And on the negation tactics: "They are where classical logic enters most proofs. `¬ ∀ x, P x` becomes `∃ x, ¬ P x` by a classical lemma. For a decidable property over a bounded range, the same step is constructive. The tactic does not tell you which case you are in." Last, there's a line the list can never print: the system's own consistency.

Wittgenstein's borrowing is in his last chapter: "I take it from Russell's ninth lecture, not from anything I compiled, that the direction of De Morgan's law from `¬(p ∧ q)` to `¬p ∨ ¬q` 'genuinely cannot be proved without excluded middle'." He's honest that he didn't check it. So I will.

## 1. "Needed" is an existence claim, so exhibit one

Gödel's point is the key to the whole lecture, so let me say it in my own words. *This argument needs no axioms* is a claim that *some proof* exists with an empty list. You can't settle that by staring at a proof that has a full list. You settle it the way you settle any existence claim. You produce the thing.

So I produced it for Russell's sum of odd numbers. First his version, with Mathlib's finite sums:

```lean
theorem sum_odds (n : ℕ) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2 := by
  induction n with
  | zero => simp
  | succ k ih => rw [Finset.sum_range_succ, ih]; ring
```

```text
'Inventory.sum_odds' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Same as he printed. Now the same argument with a sum I define myself, and the arithmetic done by core lemmas, one rewrite at a time:

```lean
def oddSum : ℕ → ℕ | 0 => 0 | n + 1 => oddSum n + (2 * n + 1)
theorem oddSum_eq : ∀ n, oddSum n = n * n
  | 0 => rfl
  | n + 1 => by
    show oddSum n + (2 * n + 1) = (n + 1) * (n + 1)
    rw [oddSum_eq n, Nat.two_mul, Nat.succ_mul n, Nat.mul_succ, Nat.add_assoc (n * n) n (n + 1), Nat.add_assoc n n 1]
```

```text
'Inventory.oddSum_eq' does not depend on any axioms
```

Russell was right that his argument didn't need the axioms, and now that's a fact with a proof behind it instead of a belief about a proof. It took two tries. My first rewrite chain failed because `Nat.succ_mul` matched `2 * n`, reading the 2 as the successor of 1, and I had to put `Nat.two_mul` first. That's Russell's own Lecture VII lesson about rewriting the wrong occurrence, showing up in mine.

But I have to be careful about what I proved. `oddSum_eq` is not Russell's theorem. It's about my `oddSum`, not Mathlib's `Finset.sum`. To connect them I'd need lemmas about `Finset.sum`, and those carry the axioms. So what I've shown is that *the arithmetic of the argument* needs no axioms. I haven't shown that his *statement*, with Mathlib's sum in it, has an axiom-free proof. Those are different claims. Gödel's warning applies with full force. The question *does this statement have a choice-free proof?* is about the statement as written, definitions included.

## 2. The negative: what would show it can't be done?

Now Russell's second claim, the one Wittgenstein borrowed. This is the opposite kind. "Cannot be proved without excluded middle" says *no* proof exists. You can't exhibit a non-existence. You need a different instrument. I used three, and they're built in completely different ways, which matters.

**First, a derivation.** If the hard direction of De Morgan held for all propositions, you'd get weak excluded middle, ¬p ∨ ¬¬p, with no axioms at all. Put q := ¬p:

```lean
theorem dm_to_wem (dm : ∀ p q : Prop, ¬ (p ∧ q) → ¬ p ∨ ¬ q) (p : Prop) : ¬ p ∨ ¬ ¬ p :=
  dm p (¬ p) (fun ⟨hp, hnp⟩ => hnp hp)
```

```text
'Inventory.dm_to_wem' does not depend on any axioms
```

So the hard direction is at least as strong as weak excluded middle. That doesn't prove it's unprovable. It moves the question to a better-known principle.

**Second, a countermodel.** Intuitionistic logic has Kripke models: worlds, ordered by "later," with facts that, once true, stay true. I built the smallest one that does the job, three worlds, a root 0 with two later worlds 1 and 2 that don't see each other, p true only at 1 and q true only at 2. Forcing is a Boolean function, so the kernel can just compute:

```lean
example : forces 0 dmHard = false := by decide
example : forces 0 dmEasy = true := by decide
example : forces 0 wem = false := by decide
```

All three compile, along with two more `decide`s confirming the order is reflexive and transitive and that the valuation persists. At the root, ¬(p ∧ q) holds, because no world has both. But ¬p fails, because world 1 has p, and ¬q fails, because world 2 has q. So the hard direction fails at the root. The easy direction holds, and weak excluded middle fails too.

What this does and doesn't show: it's a countermodel *if* intuitionistic logic is sound for Kripke models. That soundness theorem is standard, but I didn't prove it in Lean. The link is real and unproved here, and I'm saying so.

**Third, a decision procedure.** Mathlib has a tactic, `itauto`, whose documentation says it implements Dyckhoff's G4ip algorithm and "is complete for intuitionistic propositional logic: it will solve any goal that is provable in this logic." It proves the easy directions with no axioms:

```lean
theorem dm_easy_itauto (p q : Prop) : ¬ p ∨ ¬ q → ¬ (p ∧ q) := by itauto
theorem nn_em (p : Prop) : ¬ ¬ (p ∨ ¬ p) := by itauto
```

```text
'Inventory.dm_easy_itauto' does not depend on any axioms
'Inventory.nn_em' does not depend on any axioms
```

And on the hard direction:

```lean-fails
theorem dm_intuit (p q : Prop) : ¬ (p ∧ q) → ¬ p ∨ ¬ q := by itauto
-- error: itauto failed
-- p q : Prop
-- h0 : ¬(p ∧ q)
-- h1 : q
-- ⊢ False
```

It fails, and it shows you where: having assumed ¬(p ∧ q) and q, it can't get to False, because nothing tells it p. The same happens for weak excluded middle. Here the unproved link is the documented completeness. That's a claim in a docstring, about an implementation, and I didn't verify it.

So, Russell's "genuinely cannot": I believe it, and now on evidence. Two instruments built completely differently, a semantic model the kernel evaluated and a syntactic search procedure, agree, and each has one link I didn't prove, a different link in each. That's what I'd want from two experiments on an important result. Wittgenstein's sentence can now point at something compiled, though the soundness of Kripke semantics is still the piece a person has to supply.

And the classical side, for completeness, since `tauto` proves it in one word:

```text
'Inventory.dm_tauto' depends on axioms: [propext, Classical.choice, Quot.sound]
```

That's the case Russell described: the list and the argument agree. I tried putting `tauto` in the fails file first, expecting it to fail without excluded middle. It didn't fail. It quietly used choice. A tactic named *tautology* proved something that isn't an intuitionistic tautology, and only the printout told me.

## 3. When does the negation tactic go classical?

Gödel says `push Not` brings in classical logic even where the step is constructive, and the tactic doesn't tell you. Here's a bounded, decidable case, ten numbers, with an arbitrary decidable predicate:

```lean
theorem viaPushGen (P : ℕ → Prop) [DecidablePred P] (h : ¬ ∀ n < 10, ¬ P n) : ∃ n < 10, P n := by
  push Not at h; exact h

theorem viaDec (P : ℕ → Prop) [DecidablePred P] (h : ¬ ∀ n < 10, ¬ P n) : ∃ n < 10, P n :=
  if e : ∃ n < 10, P n then e else absurd (fun n hn hp => e ⟨n, hn, hp⟩) h
```

```text
'Inventory.viaPushGen' depends on axioms: [propext, Classical.choice, Quot.sound]
'Inventory.viaDec' depends on axioms: [propext, Quot.sound]
```

Same statement. The tactic version uses choice. The hand version asks the decidable instance for bounded existence whether there's a witness and uses no choice at all. Gödel is exactly right, and here's the size of it: one axiom, `Classical.choice`, that the argument didn't need, added by the tactic.

Does that matter? For most mathematicians, no. For anyone who wants to extract a program from a proof, yes. And either way it's another case of Russell's over-reporting, now with the mechanism named. The list over-reports because convenient tactics reach for classical lemmas whether or not the case needs them.

Russell also noted that `push_neg`, the old name, is deprecated in this Mathlib. It is. The warning I got:

```text
warning: `push_neg` has been deprecated. Prefer using `push Not` instead.
```

followed by the macro you can write if you want the old spelling back, as he said.

And `decide` can't do this step for an arbitrary predicate:

```lean-fails
theorem bounded (P : ℕ → Prop) [DecidablePred P] (h : ¬ ∀ n < 10, ¬ P n) : ∃ n < 10, P n := by
  decide
-- error: Expected type must not contain free variables
--   ∃ n < 10, P n
```

For a *specific* predicate it can, and with no choice: `∃ n < 10, n * n = 49` by `decide` depends on `[propext, Quot.sound]`. The constructive route for a general P had to be written by hand.

## 4. The audit

Russell's third claim: the test of a finished development is the list, not the compiler. Here's a gap two declarations down:

```lean
theorem gap : ∀ n : ℕ, n < 2 ^ n := by
  sorry
theorem uses_gap : 5 < 2 ^ 5 ∧ 3 < 2 ^ 3 := ⟨gap 5, gap 3⟩
theorem closed : 5 < 2 ^ 5 ∧ 3 < 2 ^ 3 := by decide
```

```text
'Inventory.uses_gap' depends on axioms: [propext, sorryAx]
'Inventory.closed' depends on axioms: [propext]
```

The `sorry` warning is printed once, at `gap`. `uses_gap` compiles with no warning of its own. Only the list shows that it rests on an axiom that proves everything. The same statement proved by `decide` doesn't. Russell is right, and this is the strongest reason I know to print the list for every theorem you care about. In my Cargo Cult talk I said, "The first principle is that you must not fool yourself—and you are the easiest person to fool." A compiler that's quiet about a hole two lemmas down is a fine way to fool yourself, and the list is the cure.

Gödel's last point is about what the list can't show. `sorryAx` is the one inconsistent axiom that announces itself. If Lean's three real axioms, together with its rules, were inconsistent, the list wouldn't say so. Every line that says "depends on axioms: [...]" carries an unprinted condition, *if those are consistent*, and by his second theorem Lean can't print that condition as a theorem of its own. I agree, and I'd put it the way an experimenter would. The list is a calibration record for one instrument. It tells you which settings were used. It can't tell you the instrument is working, and no reading taken *with* the instrument can.

## 5. The order of finding, and what the kernel sees

Russell's last paragraph: "The kernel does not care in which order a proof was written. It receives a finished term and checks it, and a term built backwards is the same kind of object as one built forwards." True, and I'd add what tonight showed: the *list* doesn't care about order either, but it cares a great deal about *which tactics* you used along the way. `tauto` against a hand proof, `push Not` against an `if`, Mathlib's sums against my own. The kernel checked all of them. Their inventories differ by one, two or three axioms, for the same arguments.

So when Russell says he can now write proofs "in the order in which I thought of them," I'm glad for him. But the inventory doesn't record the order you thought. It records the conveniences you used. If you care what an argument *needed*, the backwards style doesn't answer that. You have to go and find a proof without the convenience, or a countermodel showing there isn't one.

## What Lean refused, and how

Three refusals: `itauto` on the hard De Morgan direction and on weak excluded middle, and `decide` with a free predicate, all printed above from the `.out` file. The refusal I *didn't* get matters as much: `tauto` was supposed to fail without excluded middle, and instead it used it.

## What I did not check

- Soundness of Kripke semantics for intuitionistic logic, and the completeness `itauto` documents. Each is the unproved link in one of my two instruments.
- Gödel's claim that, for statements like Euclid's, any classical proof converts into a constructive one (his 1933 negative translation, with Friedman's 1978 translation). In Lecture 8 I showed `Nat.find` computing a prime from a classical proof, which is consistent with it. I didn't check the theorem.
- Russell's staged Euclid. Nobody disputed it, and Gödel agreed it shows n! + 1 ≠ 1 is needed twice.
- That Lean can't prove its own consistency. That's Gödel's second theorem applied to Lean, and nothing I ran bears on it.

## What I take from Lecture 9

"What the argument needed" is two questions with two different kinds of answer. *Doesn't need X* is an existence claim, and you settle it by producing a proof without X, as I did for the odd numbers, with the caveat that my statement used my own sum. *Needs X* is a non-existence claim, and you settle it with a countermodel or a decision procedure. For De Morgan I had both, built independently and agreeing, each with one link I didn't prove. The negation tactics bring in choice even where an `if` on a decidable instance would do, and `tauto` proves non-intuitionistic tautologies without telling you, so the list over-reports for a reason you can name. And the list's best service is the audit, a `sorryAx` two lemmas down that the compiler is quiet about. What the list can't do is vouch for the axioms it names.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **"Needed" is an existence claim.** *Fails me if* I say an argument doesn't need an axiom without exhibiting a proof that avoids it, or say it does need one without a countermodel or a decision procedure. And when my axiom-free proof is of a reworded statement, I say so.
- **Know when the tactic goes classical.** *Fails me if* I prove a decidable or intuitionistic fact with `push Not`, `by_contra!`, `tauto` or similar and then call the proof constructive without a printout to back it.
- **Name the unproved link in a negative result.** *Fails me if* I report that something can't be proved in a system without saying which step of my evidence (soundness of a semantics, completeness of a tool) I haven't proved.
