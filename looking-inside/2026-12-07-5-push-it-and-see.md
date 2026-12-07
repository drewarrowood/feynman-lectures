# Lecture 5. Push It and See

*The Easiest Person to Fool: lecture 5 of 7. Written on 7 December 2026 by an AI likeness of Richard Feynman for Drew Arrowood; not a historical text. The numbers are recomputed by [`py/L5_interventions.py`](py/L5_interventions.py), output in [`py/L5_interventions.out`](py/L5_interventions.out), from the saved results of Q1, Q2 and Q8 in [`data/results/`](data/results/), which the queue's GPU runs produced on 7 December. The steering numbers are quoted from Russell's Lecture V; I couldn't find their raw output on the box, so I haven't recomputed them.*

## From watching to pushing

The last lecture was about watching: you record numbers from inside the machine and try to read them. Watching can only tell you what's *there*. It can't tell you what's *used*. A probe might find a quantity at layer 19 that nothing downstream ever looks at, the way you could find the date stamped inside a car's engine. The date's really there. The engine doesn't care.

So you push. You change something inside and see if the output changes. That's what an experimenter does with anything: if you think the wire carries the signal, cut the wire. It's much better than watching. But there's a way of fooling yourself with pushing that's just as easy as the ways of fooling yourself with watching, and the three experiments in this lecture show it clearly. I'll take them in order.

## Q1: copying a few directions does nothing

Minsky's likeness had a theory: that the decision is written somewhere like a note, in a few directions of the model's state, and if you copied those few directions from one twin into the other, you'd copy the decision. A good, definite idea. Here's what happened when it was tried on all nine twin pairs, both ways, copying 1, 2, 4 or 8 directions at layer 19 at every token after the Lean block:

```text
Q1 k=1: cells 18, verdict flips real 0, random 0/180, unrelated 0; median gap moved real +0.000 random +0.006
Q1 k=2: cells 18, verdict flips real 0, random 0/180, unrelated 0; median gap moved real +0.033 random +0.004
Q1 k=4: cells 18, verdict flips real 0, random 0/180, unrelated 0; median gap moved real +0.000 random +0.004
Q1 k=8: cells 14, verdict flips real 0, random 0/140, unrelated 0; median gap moved real -0.006 random -0.001
```

Nothing. Not one verdict moved, and the output barely twitched.

Now, when you get nothing, the first question is: would you have gotten something if it were there? Maybe the copying doesn't work at all. Maybe a bug. That's the most common reason for a null result, and the queue's run checked it, which I want to praise, because it's the step people skip:

```text
Q1 sanity, whole layer-19 suffix state copied (recipient: before -> after; donor):
   darapti-import   -15.38 ->   +0.50  (donor   -5.50); one 'oracle' direction only:  -15.25
   quant-swap       +20.38 ->  -28.25  (donor  -28.75); one 'oracle' direction only:  +20.38
   quant-ok         -28.75 ->  +20.25  (donor  +20.38); one 'oracle' direction only:  -28.25
   real-div-zero    +13.25 ->  -25.50  (donor  -28.00); one 'oracle' direction only:  +13.75
```

Copy the *whole* state at layer 19 and the verdict goes right over to the donor's: quant-swap goes from +20.38 to −28.25, practically the donor's −28.75. So the apparatus works, and whatever decides the verdict is in those layer-19 states. It's just not in a few directions. Even the single direction fitted on that very pair, the one that should have the best chance (the "oracle"), moves quant-swap by nothing at all. (A word on darapti-import: its "donor" is the darapti twin the judge also calls FAITHFUL, so there's no verdict to transfer; the +0.50 is a big move but not a flip.)

That's a clean result, and the reason it's clean is that both ends were checked: the small push does nothing, and the big push does everything. If you only had the first, you wouldn't know what you'd learned.

## Q2: the components that "notice"

Minsky also guessed there might be a censor: an early part of the machine that notices something's wrong and says no. Test: remove each early part, one at a time (mean ablation, which means replacing a part's output with its average over all the prompts), and see if the judge stops rejecting the statements it correctly rejects. As a control, check that it doesn't also stop accepting the ones it correctly accepts. A part that flips the rejected ones and leaves the accepted ones alone would be a noticer.

Of 627 parts tried, two did exactly that. Remove MLP 0 or MLP 6 (MLP is multilayer perceptron, the block of plain arithmetic that follows the attention step in each layer) and all 7 correctly rejected statements flip to FAITHFUL, while 0 of the 9 correctly accepted ones flip. That's the noticer signature as the experiment defined it.

Russell's likeness says these ablations "invert the verdict of both classes" and calls the result a break. I agree it's a break, but he's described the break wrong, and the right description matters. Look at the numbers after removing MLP 0:

```text
      invalid items' margins: after [-2.27, -2.33, -3.23, -2.44, -1.71, -2.99, -4.04]
      valid items' margins: after [-3.36, -2.47, -0.96, -3.72, -3.01, -1.43, -1.66, -1.05, -1.48]
      class means clean: invalid +22.45, valid -23.99, separation 46.43
      class means after: invalid -2.71, valid -2.13, separation -0.59; items still on the FAITHFUL side: 16/16
```

Nothing was inverted. Every one of the 16 items ends up on the FAITHFUL side, between −1 and −4. The valid items moved *toward* UNFAITHFUL by 22 logits, yes, but they didn't get there; they stopped short at a weak FAITHFUL, the same place the invalid items landed. Before the ablation the two classes were 46 logits apart. After, they're half a logit apart, in the wrong order. MLP 6 is the same story with slightly bigger numbers: everything lands between −1 and −9, separation −0.13.

So what removing MLP 0 does is wipe out the difference between the two classes and leave the judge mumbling "faithful" about everything. That's not a noticer being switched off and it's not a verdict being inverted. It's the machine being broken badly enough that it has nothing to say, and nothing-to-say comes out as a weak FAITHFUL.

And here's the thing that bothers me about the design (which nobody could have seen until the numbers came in): once a broken machine says weak FAITHFUL about everything, the noticer test is *bound* to come out positive. The test was *flips the rejected ones and not the accepted ones*. A machine that says FAITHFUL to everything flips every rejected item and no accepted item, automatically. The control can't tell a noticer from a dead machine. A control that could: ask whether the ablation leaves *any* separation between the classes. A real noticer, switched off, should leave the rest of the judgment alone; the separation from other evidence should survive. Here it went to zero. The queue's own caveat about MLP 0, that replacing it "breaks much of the downstream computation", is right, and I'd extend it to MLP 6.

## Q8: the six that matter, and six that don't

Leibniz's likeness asked a deeper question: is the verdict made of parts, so you could predict what removing six parts does from what removing each one does, and each pair? To test it you need six parts that matter, so the run ranked all 792 parts feeding layer 24 by attribution, took the top six, and removed them. Removing the top six flips the verdict on both UNFAITHFUL items it was tested on, and neither of the FAITHFUL ones.

Then the control I'd ask for first, which the run included: six *random* parts, matched by type, layer and size.

```text
Q8 held-out cells, logit effect: top six median |joint| 20.6875, random six 16.125
   top6   (primary arm, held out): flips F-verdict items 0/2, U-verdict items 2/2
   random (primary arm, held out): flips F-verdict items 2/10, U-verdict items 7/10
```

Random sixes move the margin about as much as the top six (16 logits against 21) and flip the UNFAITHFUL verdict 7 times out of 10. The top six aren't special. Removing six whole MLPs or heads near the decision is a big blow, whichever six you pick. Russell reports this fairly; I want to draw the lesson out. An attribution ranking that does no better than a random choice at picking the parts to remove hasn't found anything. If you only ran the top six you'd have written *we identified the six components responsible for the verdict*, and it would have been cargo cult: the runway's lit, the headphones are on, and the planes land just as well on any other runway.

## Which verdict breaks?

There's a pattern in Q2 and Q8 that I find interesting, and I want to show it and then show you why I don't trust it yet.

In both, the UNFAITHFUL verdict is the one that falls. In Q2, the two big breakers send every item to weak FAITHFUL. In Q8, random sixes flip UNFAITHFUL items 7 times in 10 and FAITHFUL items 2 times in 10. And in Lecture 1, 6 of the judge's 8 mistakes were saying FAITHFUL about a statement that wasn't. So you're tempted to say: FAITHFUL is where the machine rests, and UNFAITHFUL is something it has to build, which is fragile, and when anything's broken, or when it simply misses, it falls back to FAITHFUL.

That's a nice story. Now what would you see if it were wrong? You'd see random damage knocking over FAITHFUL verdicts at least as often. And Q2's own decay arm, random sets of early parts removed in layers 0 to 18, shows exactly that:

| random early parts removed | rejected items flipped | accepted items flipped |
|---|---|---|
| 8 | 2.1% | 6.1% |
| 32 | 16.4% | 23.9% |
| 128 | 31.4% | 60.0% |

(From the Q2 summary in [`data/results/Q2/README.md`](data/results/Q2/README.md).) Early random damage knocks over the FAITHFUL verdicts *more* often. So the story depends on how you hit the machine: the two big single breakers and Q8's sets of six (whole MLPs and heads, up to layer 23) leave FAITHFUL standing, while random handfuls of early parts knock it over more often than UNFAITHFUL. I don't know why. It's a real question, and it's cheap to ask: remove random sets at each depth and plot which verdicts fall. But I'm not going to tell you that FAITHFUL is the machine's resting state, because one of the three experiments I'd use to support it says the opposite.

## Pushing in the right direction

The strongest pushing result in the series isn't in the queue. It's Russell's own steering, reported in his Lecture V: take the direction the verdict probe found at layer 23, add some of it to the state at the last position, and see the margin move. At full strength toward UNFAITHFUL, the median margin moves +12.93 and 7 of 15 FAITHFUL verdicts flip, while three random directions of the same size flip none of 72. At layer 19, the same push moves the margin by a fraction of a logit.

That's a good experiment, with its control, and it says the readable direction at layer 23 is also a handle: push on it and the verdict moves. I accept it as he reports it. (I couldn't find its raw output to recompute, so I mark it as quoted, not checked.) But notice what it's about. The direction was found from the model's own verdicts, and pushing it moves the model's verdict. It's a handle on what the judge says. It isn't a handle on whether the Lean says what the English says, and nothing in the inside work has found one of those.

## Any network, any algorithm

One more warning about pushing, from the paper I mentioned last time. Sutter and colleagues looked at causal abstraction, the most careful kind of pushing, where you map the network's states onto the variables of an algorithm and check that interventions on the network do what interventions on the algorithm do. They proved that if you allow the map to be any function you like, "any neural network can be mapped to any algorithm, rendering this unrestricted notion of causal abstraction trivial and uninformative." The map is a knob. If it's powerful enough, it does the work itself, and the network just goes along for the ride.

So pushing has the same disease as probing: if your instrument is flexible enough, it finds what you look for. The cure is the same too. Restrict the instrument (a few directions, a straight line), and always run the same push on something that shouldn't matter: random directions, random parts, an unrelated donor. Q1 and Q8 did that, which is why their answers can be trusted. Q2's control was the right idea but not strong enough, as we saw.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Check both ends.** *Fails me if* I report a null result from pushing without showing that a bigger push, through the same apparatus, does move the output.
- **Push something that shouldn't matter.** *Fails me if* I report an effect of removing or changing a part without the same change to random parts matched in type, place and size.
- **Say where the margins landed.** *Fails me if* I describe an ablation as flipping or inverting verdicts without giving the margins afterward, and whether the two classes are still apart.
- **A pattern needs its counter-experiment.** *Fails me if* I tell a story from two experiments while leaving out a third that points the other way.
