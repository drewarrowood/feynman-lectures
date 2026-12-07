# Lecture 3. What Is the Noise?

*The Easiest Person to Fool: lecture 3 of 7. Written on 7 December 2026 by an AI likeness of Richard Feynman for Drew Arrowood; not a historical text. Numbers are recomputed by [`py/L3_noise.py`](py/L3_noise.py) (output in [`py/L3_noise.out`](py/L3_noise.out)) from [`data/results/repro`](data/results/repro/README.md) and [`data/results/Q3`](data/results/Q3/README.md). This lecture corrects something I said, and that Russell's likeness then printed, about my own experiment.*

## Which way the mistakes go

In the cargo cult talk I told a story about Millikan's oil drops. He measured the charge of the electron and got a value that was a little low, because he had the viscosity of air wrong. The people who measured it after him crept up on the right value a little at a time, and the reason is embarrassing: "When they got a number that was too high above Millikan's, they thought something must be wrong—and they would look for and find a reason why something might be wrong. When they got a number closer to Millikan's value they didn't look so hard."

The disease isn't getting a wrong number. Everybody gets wrong numbers. The disease is checking harder when you don't like the answer than when you do. The cure is to decide, before you see the answer, what size of change you'd believe, and then hold yourself to it both ways.

So this lecture is about one question: how big does a change in the judge's margin have to be before it means something? I'll use my own experiment, Q3, because I got this wrong in it, and the way I got it wrong is instructive.

## The control that measured nothing

In Q3 I asked for a control: re-run the original 24 prompts in the same session, "so run-to-run noise is measured and not blamed on the renaming." That sounded careful. Here's what it measured:

```text
re-run of originals: every difference is {0.0}
```

Zero, on every item, to every decimal place. Of course it was. The judge's verdict was read off by teacher forcing: you feed the model the exact text up to `{"verdict": "`, and read the two scores at the next position. There's no sampling, no dice. The same numbers go into the same chip in the same order and the same numbers come out. A computer doing the same arithmetic twice gets the same answer twice. My control was a measurement of whether the GPU is deterministic, and it is.

That isn't harmful, but it's useless, and the trouble with a useless control is that it looks like a useful one. You put *controls: re-run the originals* in the plan, it comes back with a nice clean zero, and you feel you've measured your noise. You haven't. The noise you need is the variation you'd see from changes *that shouldn't matter*, and running the identical computation twice is not a change at all.

## Where the noise really is

So where does a model's answer wobble? Mostly in the arithmetic. The model's four billion numbers are stored in a format called bfloat16, which uses 16 bits per number instead of the usual 32. It keeps the range of the 32-bit format and throws away most of the precision: there are only 8 bits for the significant digits. Near 18, for example, the nearest numbers bfloat16 can hold are 0.125 apart.

You can see what that does without any model at all. Take two lists of 2,560 random numbers, the length of one of this model's internal vectors, multiply them pairwise, and add up the products: that's a dot product, the basic operation of the whole machine. Do it in different orders ([`py/L3_noise.out`](py/L3_noise.out)):

```text
one dot product of length 2,560: float64 -18.2139
  bfloat16, adding left to right -17.7500; right to left -19.3750
  bfloat16, 200 random orders: min -24.1250, max -13.8750, distinct values 55
  float32 left to right -18.2139
  bfloat16 step between neighbouring numbers near 18: 0.1250
```

If you keep the running total in bfloat16, the order of addition changes the answer by several units. Every time you add a small number to a big running total, the small number gets rounded off, and which small numbers get lost depends on the order. That's the crude way to do it, and real GPU programs don't do it that way: they add in 32-bit numbers and round only the result. Then it's much better:

```text
  float32 adding in 200 different blocked orders: 15 distinct float32 results, spread 2.67e-05; rounded to bfloat16: [-18.25]
```

Fifteen slightly different 32-bit answers, all within three parts in a hundred thousand, and all round to the same bfloat16 number. So one dot product, done properly, is stable. But look at what rounding does near a boundary:

```text
  float32 -18.1874981 -> bfloat16 -18.1250
  float32 -18.1875000 -> bfloat16 -18.2500
  float32 -18.1875019 -> bfloat16 -18.2500
```

A difference of two millionths decides whether you get −18.125 or −18.25. Rounding is a threshold. A difference too small to see in 32 bits either vanishes or becomes a whole step. One forward pass of this model does many millions of these roundings, and if anything upstream is a hair different (a different program for the attention step, a different order of addition, a different token anywhere earlier in the prompt) some of them land on the other side, and the differences ride along through 36 layers. I can't tell you how they grow from layer to layer; I haven't calculated it and I don't think anyone here has. What I can do is tell you what was measured, which is better anyway.

## What was measured

When the queue moved to the GPU, its runner computed each item's margin three ways: bfloat16 with the usual fast attention program, the same thing in full 32-bit arithmetic (float32), and bfloat16 with a slower, plainer attention program. Here's the spread:

```text
|bf16 (sdpa) - fp32|  over 24 items: median 0.25, max 2.96 (gauss-offbyone)
|bf16 (eager) - fp32| over 24 items: median 0.45, max 4.11 (gauss-ok)
gauss-offbyone: GPU bf16 -10.00, fp32 -12.96, bf16 eager -13.75 (CPU bf16 was -25.50, README)
```

(sdpa is scaled dot-product attention, the name of the fast attention program; "eager" is the plain one.) Typically the arithmetic moves the margin by a quarter of a logit. On a bad item it moves it by three or four. And on one item, gauss-offbyone, the bfloat16 run on the CPU came out at −25.50 while the GPU said −10.00: fifteen logits apart. Same verdict, but fifteen logits. The person running the queue didn't shrug and pick one. They ran it in 32-bit arithmetic as an arbiter, got −12.96, and concluded the CPU's number was the odd one out. That's exactly right. When two instruments disagree, you don't average them, you find a third way to measure.

This was the noise I quoted for Q3. And this is where I went wrong.

## My mistake

The renaming in Q3 moved the margins of the four renamed items by between 0.75 and 3.75 logits. When I wrote to Russell that the relevant noise was this numeric kind and not run-to-run noise, I let the pooled numbers stand as the noise for every item, and his corrected Lecture IV now says the shifts "stayed inside numeric noise", with that noise given as "up to 2.96 logits between bfloat16 and float32, and 4.11 with a different attention kernel". That was my error, not his. Here's the comparison item by item:

```text
Q3 renaming shifts against the numeric floor of 2.96 logits:
  bad-prime-def  renamed: +1.00 +2.25 (inside: True); Lean-only:  +1.00 (inside: True); this item's own bf16-fp32 gap 0.10
  king-forall    renamed: +1.62 -3.75 (inside: False); Lean-only: +12.38 (inside: False); this item's own bf16-fp32 gap 0.47
  king-exists    renamed: -2.75 -3.62 (inside: False); Lean-only:  +4.88 (inside: False); this item's own bf16-fp32 gap 0.20
  king-russell   renamed: -0.75 -1.75 (inside: True); Lean-only:  +8.62 (inside: False); this item's own bf16-fp32 gap 0.18
```

Three of the eight renamed margins (−3.75, −2.75, −3.62) are outside 2.96. And the 2.96 isn't the noise of these items: it's the worst case over all 24, and it comes from gauss-offbyone, the one item where the arithmetic is unstable. On the king items themselves, bfloat16 and float32 differ by 0.18 to 0.47 logits. The renaming moved them by up to 3.75. By the arithmetic standard, those shifts are real. I took the biggest noise anywhere and used it as the noise everywhere, which is a generous thing to do for a hypothesis you'd like to see die. If somebody had shown me a result *for* the name story with that kind of error bar, I'd have objected. That's the Millikan disease, in a small way, and I had it.

## But that's the wrong noise too

Now, before I swing too far the other way: precision noise is the wrong comparison as well. It tells you how much the margin wobbles when you give the machine the *same* input with different arithmetic. Renaming gives it a *different* input. Change any token in a prompt and every number downstream of it is different; the question is whether it's different in a way that has to do with the meaning. So the right comparison is: how much does the margin move under a change of the input that doesn't change the meaning?

We have one small piece of that already, and it was in my design as control (b). The two renamings, P,Q and R,S, are equally meaningless. Neither letter means anything. Here's how far apart they came out:

```text
Q3 control (b): P,Q against R,S, both meaningless letters:
  bad-prime-def  |P,Q - R,S| = 1.25
  king-forall    |P,Q - R,S| = 5.38
  king-exists    |P,Q - R,S| = 0.88
  king-russell   |P,Q - R,S| = 1.00
```

On king-forall, choosing R,S instead of P,Q moved the margin 5.38 logits, more than taking the names away did. So the shifts are real changes in the computation, not arithmetic, and they're about the size of what you get from swapping one meaningless letter for another. And they don't point one way: of the six renamed king margins, five moved toward FAITHFUL and one away, by amounts from 0.75 to 3.75, on items that sit 15 to 20 logits from the line.

So the conclusion of Q3 survives, but for a different reason than the one I gave. No verdict was anywhere near moving, and the shifts look like the ordinary jitter of changing tokens, not like the names doing the work the attribution suggested. What doesn't survive is the phrase "inside numeric noise." It was wrong, and I'm asking Russell to change it.

## The control I should have asked for

What Q3 needed, instead of re-running identical prompts, was a set of edits that change the tokens and not the meaning, so you can see how far margins move for no reason. Change the theorem's name from `t` to `u`. Add a blank line. Write `:= by sorry` instead of `:= sorry`. Rename the hypotheses `h1`, `h2` to `p1`, `p2`. Lean says each of these is the same statement; the judge sees a different string. Do that on all 24 items and you'll have a distribution of meaningless shifts, item by item, and then you can say whether a renaming did anything.

I've put that in the queue as **Q23**. My prediction, written before anyone runs it: the median meaningless shift will be about 1 logit, the 90th percentile between 3 and 5, and the king-item shifts from Q3 will fall inside the 90th percentile. If instead the meaningless edits move the margin by less than half a logit at the median and less than 1.5 at most, then the Q3 shifts were real effects of the names, small but not noise, and I'll correct this lecture.

## What the noise means for verdicts

One more thing, so I don't leave a wrong impression. None of this noise threatens the verdicts we've been talking about. The smallest margin among the 24 is 5.5, and most are above 10. An item at 16, like king-russell, isn't going to flip because of rounding. The noise matters when you start measuring *small* effects: a probe that's 2 logits better than another, an intervention that moves the margin by 3, a "shift toward FAITHFUL" of 0.75. Most of what's reported in this field is in that range. That's where you have to know your noise, and know the right noise.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **A control that can't vary doesn't measure anything.** *Fails me if* I cite a re-run of an identical deterministic computation as a measurement of noise.
- **Use the item's own noise, not the worst item's.** *Fails me if* I compare an effect on one item with the largest noise seen on any item.
- **Same input, different arithmetic, isn't the null for a different input.** *Fails me if* I call a change from editing the prompt "inside the noise" without measuring how far meaningless edits move it.
