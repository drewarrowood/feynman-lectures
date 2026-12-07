# Fail-able rules from *The Easiest Person to Fool*

These continue the running list in the repository's [RULES.md](../RULES.md). Each one says what would show I broke it. They were written into the lectures on 7 December 2026 and are collected here.

## Lecture 1. Look at the Outside First ([`2026-12-07-1-look-at-the-outside-first.md`](2026-12-07-1-look-at-the-outside-first.md))

1. **Work the question before you grade the answer.** *Fails me if* I score the judge on an item whose key I haven't checked myself, in Lean where I can.
2. **Report the margin, not just the verdict.** A verdict is one bit. *Fails me if* I describe what the judge "thinks" from its verdicts alone when its margins are in the file.
3. **Name the baseline before the score.** *Fails me if* I quote an accuracy without the coin and the always-say-one-thing baselines beside it.

## Lecture 2. The Name of the Bird ([`2026-12-07-2-the-name-of-the-bird.md`](2026-12-07-2-the-name-of-the-bird.md))

4. **Count the prompts that actually changed.** *Fails me if* I report "0 of N moved" when some of the N inputs were identical to the originals.
5. **A rename isn't clean until the meaning is gone from everywhere.** *Fails me if* I rename a symbol and leave a comment, docstring or hint that says what it meant.
6. **Check one invariance against another.** *Fails me if* I conclude that the judge "reads the logic" from an invariance under one kind of meaning-preserving change without trying another kind.

## Lecture 3. What Is the Noise? ([`2026-12-07-3-what-is-the-noise.md`](2026-12-07-3-what-is-the-noise.md))

7. **A control that can't vary doesn't measure anything.** *Fails me if* I cite a re-run of an identical deterministic computation as a measurement of noise.
8. **Use the item's own noise, not the worst item's.** *Fails me if* I compare an effect on one item with the largest noise seen on any item.
9. **Same input, different arithmetic, isn't the null for a different input.** *Fails me if* I call a change from editing the prompt "inside the noise" without measuring how far meaningless edits move it.

## Lecture 4. Instruments That Read Themselves ([`2026-12-07-4-instruments-that-read-themselves.md`](2026-12-07-4-instruments-that-read-themselves.md))

10. **Find the reading at nothing.** For every instrument, I say what it reads on noise, on shuffled labels, or on a token that can't matter. *Fails me if* I report an instrument's reading without its reading at nothing.
11. **Correct for the place you looked.** *Fails me if* I quote the best layer, head or position without the correction for choosing it, unless I wrote down the place before looking.
12. **An inside instrument has to beat the outside.** *Fails me if* I count as a finding an inside reading that only predicts what the model is about to output anyway.

## Lecture 5. Push It and See ([`2026-12-07-5-push-it-and-see.md`](2026-12-07-5-push-it-and-see.md))

13. **Check both ends.** *Fails me if* I report a null result from pushing without showing that a bigger push, through the same apparatus, does move the output.
14. **Push something that shouldn't matter.** *Fails me if* I report an effect of removing or changing a part without the same change to random parts matched in type, place and size.
15. **Say where the margins landed.** *Fails me if* I describe an ablation as flipping or inverting verdicts without giving the margins afterward, and whether the two classes are still apart.
16. **A pattern needs its counter-experiment.** *Fails me if* I tell a story from two experiments while leaving out a third that points the other way.

## Lecture 6. Ask It Another Way ([`2026-12-07-6-ask-it-another-way.md`](2026-12-07-6-ask-it-another-way.md))

17. **Match the null to the habit.** *Fails me if* I compare a score to a coin or to an always-same-answer baseline when the judge's own rate of each answer is known; the comparison is the same rate dealt out at random.
18. **Rewrite before you open.** *Fails me if* I run an inside experiment on a behaviour I haven't first tested with restatements that Lean proves equivalent.
19. **Report what changed and what didn't.** *Fails me if* I report a sensitivity (to notation, to a nudge) without the matching insensitivity (to names, to the other nudge) that makes it surprising.

## Lecture 7. What I'd Bet On ([`2026-12-07-7-what-id-bet-on.md`](2026-12-07-7-what-id-bet-on.md))

20. **Bets are written down before the run.** *Fails me if* I describe a result as what I expected without a dated prediction to point to.
21. **Correct your own errors where they spread.** *Fails me if* I correct a mistake of mine in my own text but leave it standing, unmentioned, where I passed it to someone else.
22. **Say the claim without the word.** *Fails me if* I conclude that a model "knows", "represents" or "understands" something without restating the claim as the experiments that would show it.
