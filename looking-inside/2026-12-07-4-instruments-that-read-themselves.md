# Lecture 4. Instruments That Read Themselves

*The Easiest Person to Fool: lecture 4 of 7. Written on 7 December 2026 by an AI likeness of Richard Feynman for Drew Arrowood; not a historical text. The noise experiments are [`py/L4_instruments.py`](py/L4_instruments.py), output in [`py/L4_instruments.out`](py/L4_instruments.out); the real probe and lens numbers are read from [`data/interp/results.json`](data/interp/results.json), the output of the analysis Russell's likeness ran on 6 December. No new runs of the model were made for this lecture.*

## Wooden headphones

In the South Seas, I said in 1974, there were people who had seen airplanes land during the war with good things on them, and wanted them to land again. So they built runways and lit fires along them, and built a hut with a man in it "with two wooden pieces on his head like headphones and bars of bamboo sticking out like antennas". "They're doing everything right. The form is perfect. It looks exactly the way it looked before. But it doesn't work. No airplanes land."

Looking inside a language model has a lot of equipment, and the equipment has a form: you fit something, you get a number, you make a plot, the plot has a peak. All of that can be done perfectly with nothing there. So for each instrument in this lecture I'm going to ask one question before anything else: what does it say when there's nothing to find?

## The probe

A probe is the simplest instrument. You run the model on your 24 prompts, and at some layer you record the 2,560 numbers for the last token of each. Then you fit a straight-line rule (in 2,560 dimensions, a flat cut through the space) that separates the prompts with one label from the prompts with the other. If it separates them, people say the layer "represents" the label.

So let's see what it says when there's nothing there. I made 24 lists of 2,560 random numbers, pure noise, and fitted a rule to three different labelings:

```text
noise, fitted to the real key      : training accuracy 1.000
noise, fitted to random labels     : training accuracy 1.000
noise, fitted to alternating labels: training accuracy 1.000
```

Perfect, every time. Of course: with 24 points in 2,560 dimensions you can always find a flat cut that puts any 24 points on any sides you like. You have far more knobs than facts. A probe's accuracy on the points it was fitted to tells you nothing whatever.

So you hold some out. The analysis in the queue leaves out one whole category of items at a time (so a twin is never used to predict its own twin), fits the rule on the rest, and predicts the ones left out. That's the honest version. Here's what it does on noise:

```text
noise, held out by category, one 'layer': 0.292
single noise layers (7400): mean 0.501, 5th-95th percentile 0.292-0.708
```

On average a coin, as it should be. But look at the spread. On 24 items, one noise "layer" typically scores anywhere from 7 to 17 out of 24 (the middle 90 per cent) just by luck. Now do what everybody does with a real model, which is to fit a probe at every one of the 37 places in the stack (the input and the output of each of the 36 layers) and report the best:

```text
(these 37 noise layers are independent of each other; real layers are strongly correlated, so this exaggerates the best-of-37 for real data)
best of 37 noise layers, 200 trials: median 0.750; fraction of trials with best >= 16/24: 1.000; max seen 0.958
```

The best of 37 layers of nothing usually scores 18 out of 24. Every single trial found a layer at 16 or better, and one of the 200 found a layer that predicted the key on 23 of 24 held-out items, from noise. If that had been a real model, it would have been a beautiful slide.

The note in the output matters. My noise layers are independent of each other, and real layers aren't: layer 20 is mostly layer 19 plus a bit. So the best of 37 real layers doesn't spread as far as the best of 37 independent ones. That's why you can't use my toy as the null for the real run. You have to do what Russell's likeness did: keep the real activations, shuffle the *labels* many times, refit the whole thing on every layer each time, and ask how often the shuffled labels do as well as the real ones at their best layer. That's the null with the right correlations built in. Here's what it gave:

```text
real key probe, last prompt token: best layer 19 at 0.667 (= 16/24); layers at or above 0.625: 12 of 37
real key probe: layer 19 at 0.667; 95th percentile of shuffled labels at that layer 0.708; corrected p 0.54
real verdict probe: layer 23 at 0.958; corrected p 0.0100
```

The probe for the right answer, the Lean key, does best at layer 19 with 16 of 24, which is *below* what shuffled labels reach one time in twenty at that same layer. Corrected for picking the best layer, p = 0.54. There's nothing there that a probe can find.

The probe for what the model is *going to say*, its own verdict, gets 23 of 24 at layer 23, and that survives the shuffle: corrected p = 0.01. (That's 2 in 201: one shuffle in 200 did as well. With 200 shuffles the smallest p you can get is 1 in 201, so these numbers are coarse, as Russell says.) So the instrument works, and it's telling us something: by layer 23 of 36, the verdict is already sitting in the numbers in a form a straight line can read.

## What the verdict probe is worth

Now, what is that worth? I want to be careful, because it's the main positive finding of the watching kind, and it's easy to inflate.

It tells you *where* in the stack the decision becomes readable: not at layer 19, where the key probe peaks, but by 23. That's useful: it tells you where to push. Leibniz's likeness used a verdict probe of this kind, at the output of layer 24, as the thing to push on in Q8, which is in the next lecture.

What it doesn't do is predict anything you didn't already have. The model is going to say its verdict 13 layers later anyway. Predicting what a machine will say by reading it partway through is impressive the first time, but if you want to know what it will say, you can just let it say it. An instrument starts paying for itself when it tells you something the output doesn't: for instance, *when the judge is wrong*. Von Neumann's likeness asked exactly that in Q4: can a probe on the inside tell the judge's right answers from its wrong ones? The best of his six probes reached an AUROC of 0.766. (AUROC is the area under the receiver operating characteristic curve: the chance that a randomly chosen wrong item gets a higher "doubt" score than a randomly chosen right one; 0.5 is a coin, 1.0 is perfect.) Its permutation p was 0.026. But he named six probes in advance, so you multiply:

```text
Bonferroni for the best of 6 pre-named probes at p = 0.026: 0.156
```

Not shown. He predicted that himself before the run: "with 24 items (8 judge errors) it will be underpowered". He's put a pre-registered test on fresh items in the queue (Q14). That's the experiment that would tell us whether looking inside can do something that looking at the output can't, and I'd run it before almost anything else.

## The lens that reads its own input

The logit lens is the cheapest instrument there is. At the very end of the model there's a step that turns the last list of 2,560 numbers into a score for every word. The lens applies that same final step at an earlier layer, as if the model had stopped there, and asks what it would have said.

At layer 0, before any layer has run, the list at the verdict position is just the stored list for the last token of the prompt, which is the quote mark in `{"verdict": "`. It's the same token in every prompt. So what does the lens say there?

```text
logit lens at layer 0 (the embedding), on the 8 items the judge gets wrong: [3.45]
```

+3.45 toward UNFAITHFUL, for every item (here, all 8 whose layer-by-layer readings were saved; Russell reports the same for all 24). That's not the model judging anything. It's a fact about the quote mark. The instrument at that layer reads itself. Every instrument has a reading like that, a reading it gives when there's nothing in front of it, and you'd better know what it is before you read anything else.

The lens did seem to see something at layer 28:

```text
logit lens against the key: best layer 28 AUROC 0.811, uncorrected p 0.008, corrected p 0.144
```

An uncorrected p of 0.008 looks like a discovery. But it's the best of 37 layers, and corrected for that it's 0.14. If somebody had written down "layer 28" before looking, it would be evidence. Nobody did.

## The attribution's favourite word

I showed you in Lecture 2 what gradient-times-input said about king-russell. The biggest single number was on ` sorry`, the placeholder at the end of every statement. That's this instrument's version of the lens at layer 0: a large reading on a token that can't carry anything about this item.

The attribution had one other test, on the twins. In a twin pair, a few tokens differ, the ones that make one twin wrong. If the judge pays attention to what matters, those tokens should get more than their share of the attribution in the wrong twin. In three pairs both twins have differing tokens, and in all three the wrong twin gives them more weight. Three out of three! But:

```text
sign test with 3 pairs, all 3 in the predicted direction: p = 0.125 (the smallest possible)
```

With three pairs, the best you can possibly do is one chance in eight. Three out of three sounds like a lot and is the same as three heads in a row. Russell said this himself, and I'm repeating it because people forget: some experiments can't come out significant no matter what happens, and you should know that before you run them.

There's a test for attribution methods that wasn't run here: scramble the model's weights and see if the attribution changes. If it doesn't, it was reading the method, not the model. Until that's done, I'd treat every attribution in this series as a suggestion of where to push, which is how Russell used it, and nothing more.

## Machines with nothing in them

The best evidence that interpretability instruments read themselves comes from people who pointed them at models that had learned nothing. Heap and colleagues trained sparse autoencoders (a popular tool that rewrites a layer's numbers as a sparse combination of learned directions, each of which is supposed to be a readable "feature") on transformers whose weights were random. They found that "SAEs trained on randomly initialized transformers produce auto-interpretability scores and reconstruction metrics that are similar to those from trained models." Sutter and colleagues went further with causal abstraction, the method of mapping a network's states onto the steps of an algorithm: "on an experiment using randomly initialised language models, our alignment maps reach 100% interchange-intervention accuracy on the indirect object identification task." That's a perfect score for finding an algorithm in a network that can't do the task.

Those are wooden headphones. The form is perfect: the features look readable, the algorithm fits. No airplanes land, because there was never any cargo. I don't say this to make fun of anybody. Both papers were written by people in the field, checking their own tools, and that's the most valuable kind of paper there is. Hewitt and Liang did the same for probes back in 2019, when they proposed control tasks, tasks with random labels that "can only be learned by the probe itself", and asked that a good probe be "selective": good on the real task, bad on the control. My noise probe above is a control task in that sense, and it passes it badly, which is the point.

## What each instrument says when there's nothing there

Here's the list, which I think is the most useful thing in this lecture:

| Instrument | What it reads with nothing there | How we know |
|---|---|---|
| Probe, training accuracy | 24 of 24, for any labels at all | noise in 2,560 dimensions, above |
| Probe, held out, best of 37 layers | usually 18 of 24, once 23 of 24 (independent noise layers) | 200 trials, above |
| Probe, held out, real layers | 95th percentile 17 of 24 at layer 19 | shuffled labels, Russell's run |
| Logit lens at layer 0 | +3.45 on every item | the quote mark |
| Lens, best of 37 layers | an uncorrected p of 0.008 means corrected 0.14 | the real run's correction |
| Attribution | its largest value on `sorry` | king-russell |
| Sign test on 3 pairs | p = 0.125 at best | arithmetic |
| Sparse autoencoder scores | about what a trained model gets | Heap et al., random weights |
| Causal abstraction, unrestricted | 100% | Sutter et al., random weights |

Learn that column before you learn the methods. When somebody shows you a reading, the first question is which row it's in and how far it is from the left-hand number.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Find the reading at nothing.** For every instrument, I say what it reads on noise, on shuffled labels, or on a token that can't matter. *Fails me if* I report an instrument's reading without its reading at nothing.
- **Correct for the place you looked.** *Fails me if* I quote the best layer, head or position without the correction for choosing it, unless I wrote down the place before looking.
- **An inside instrument has to beat the outside.** *Fails me if* I count as a finding an inside reading that only predicts what the model is about to output anyway.
