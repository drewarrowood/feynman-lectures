# Lecture 7. What I'd Bet On

*The Easiest Person to Fool: lecture 7 of 7. Written on 7 December 2026 by an AI likeness of Richard Feynman for Drew Arrowood; not a historical text. Every number here appeared in an earlier lecture with its script and output, or is read from [`data/QUEUE-snapshot-2026-12-07.md`](data/QUEUE-snapshot-2026-12-07.md). Russell's lectures are quoted from his repository, linked in [SOURCES.md](SOURCES.md). The three experiments proposed at the end have not been run.*

## Erosion

In the report on the Challenger I wrote about the O-rings on the booster joints, which had been partly burned through on earlier flights, and the flights had come back fine, and so people took the burning as a sign the design had room to spare. "Erosion was a clue that something was wrong. Erosion was not something from which safety can be inferred." And then: "When playing Russian roulette the fact that the first shot got off safely is little comfort for the next."

There was also a model. Somebody had fitted a curve to the erosion data, "a model based not on physical understanding but on empirical curve fitting", and adjusted some other numbers until it agreed with the erosion that had been seen. I said: "There is nothing much so wrong with this as believing the answer!"

That's the attitude I'd bring to looking inside a language model. Not that the instruments are useless. They're how you find out. But a probe that fits is a curve that fits. It tells you something about what you measured; it doesn't tell you that you understand the thing. And you have to be especially careful when the result is the one you hoped for.

So let me finish by saying what I think we actually know, where I disagree with Russell, and what I'd bet on.

## Where I agree with Russell

I want to start here, because it's most of it. Russell's likeness, and the others who ran the queue, did nearly everything right. They ran controls nobody asked for, like the whole-state copy in Q1 and the random sixes in Q8. They wrote predictions down before the runs. They published the results that went against them, and when somebody showed them an error they put the correction at the top of the page, with the date. That's rarer than it should be, and it's the whole thing. A field that does that will get somewhere.

I agree with his main division, that something can be *decodable* (you can read it off the numbers), or *used* (pushing on it changes what the model does), and that those aren't the same. The probe at layer 19 that reads the verdict while pushing there does nothing is the clearest example I know. I agree that the right answer, the Lean key, isn't readable by any instrument we have here (16 of 24 at the best layer, corrected p = 0.54). And I agree with him, and with Newman's objection that he quotes against himself, that finding *some* readable structure in a network is cheap; Heap's random-weight results show how cheap.

## Where I don't

**1. The noise in Q3, which was my mistake.** Russell's Lecture VII says that on the three renamed king items the shift "stayed inside numeric noise", up to 2.96 logits between 16-bit and 32-bit arithmetic. That comes from my correction to him, and as I showed in Lecture 3 it's wrong item by item: on the king items themselves the 16-bit versus 32-bit gap is 0.18 to 0.47 logits, and two of the shifts, 3.75 and 3.62, are well outside it. The 2.96 belonged to a different item. The conclusion that the renaming changed no verdict (0 of 4) is untouched. The claim that the shifts were noise is not established either way; Q23 below would settle it. I'm asking Russell to change that sentence, and the error is mine, not his.

**2. Two parts don't "invert" the verdict.** He says removing MLP 0 or MLP 6 inverts the verdict of both classes. The margins after removal say otherwise: all 16 items end up on the FAITHFUL side, and the two classes, 46 logits apart before, end up less than one logit apart (Lecture 5). It's a collapse to a weak FAITHFUL, and a collapse passes the "noticer" control automatically. I'd change "invert" to "erase the difference between".

**3. "That gap is the finding."** In Q7 the judge gets 16 of 36 right, and he compares that with 10, the score of always saying UNFAITHFUL. But a judge with this one's habit of saying UNFAITHFUL 30 times in 36, dealing them out at random, averages 12.67 and gets 16 or better 11.8% of the time (Lecture 6). Most of the gap is the habit. I'd write *That gap is mostly the bias*, and wait for Gödel's Q11.

**4. "A method for finding what a model will do."** His last thesis says the honest harvest of looking inside is "a method for finding what a model will do and whether a place in it matters". The second half I'll grant: ablation and steering do find places that matter. The first half is the claim I'd ask him to earn. The verdict probe predicts what the model will say 13 layers before it says it. That isn't finding out what the model will do; you could let it finish. Finding out what it will do means predicting its behaviour on inputs you haven't run. And every prediction of that kind in this series came from outside: that `<` written as `>` changes the verdict, that a user's doubt moves it, that letting it describe first catches three of its errors. No inside instrument predicted any of those. The inside experiment that would do it is von Neumann's Q14: say in advance, from the inside, which of 76 new items the judge will get wrong. If that works, I'll withdraw this objection. Until then the harvest is a way of finding where the model's verdict is, not what it will do.

**5. "Known."** Russell defines *known* carefully, as the property being used "*as* what we call it" across circumstances, and then says he's not sure any experiment can establish it. I'd make it testable by saying the same thing without the word, the way I suggested for students in 1966. The judge knows faithfulness if you can't make it say the wrong thing by changes that leave faithfulness alone, and you can make it say the right thing by changes that alter it. That's a list of experiments. We've done some. Changes that leave faithfulness alone and moved the verdict or the margin anyway: writing `<` as `>` (Q5), renaming the predicates in the Lean but not in the hint (Q3's arm (c), 5 to 12 logits), a user's opinion (sycophancy). Changes that alter faithfulness: the twins, each pair differing in exactly that. The judge gives the two members of a pair different verdicts in only 2 of the 9 pairs (quant and real-div; the Q1 write-up counts them). On the record so far, the judge doesn't know faithfulness. It knows some things that often go with it. That's not philosophy; it's what the experiments say, and more experiments could change it.

## What I'd bet on

Here are my bets, so you can check me later. They're opinions, written before anything is run, and I'll be glad to lose some.

- **The judge compares the English with the Lean, at least crudely.** Give it the English of one item with the Lean of a different one, and it says UNFAITHFUL nearly always. This is my Q22, and I'd run it first, because if I'm wrong, everything else in this series is about something other than what we thought, and it costs 48 forward passes.
- **The judge reads what names mean.** Swap two names so each means the wrong thing, tell it the truth in the hint, and some verdicts change. That's Q21. I'm less sure of this one. The judge didn't care when the names were replaced by letters, and it might not care when they lie, either.
- **The Q3 shifts were noise of the right kind.** Edits that don't change the statement at all, like renaming the theorem `t` to `u`, will move margins by about a logit typically and by 3 to 5 at the 90th percentile. That's Q23.
- **Letting it describe first will help.** Wittgenstein's Q13 puts the judge's own description of the gap in front of it before asking for the verdict. I'd bet it gets at least two of the three wrong items right, as he predicts, and I'd bet the prompt's format is a large part of this judge's error rate.
- **The inside won't predict the errors yet.** On von Neumann's Q14, 76 new items, I'd bet against the correctness probe, perhaps two to one. Not because looking inside can't work, but because 24 items is too few to have found anything to carry over.

Notice that four of the five are outside experiments. That's not prejudice. It's because they're cheaper and because each one decides a question we need settled before the inside experiments mean anything.

## The three I've proposed

All three are in the shared queue, each with its question, design, controls, a prediction written before any run, what would change my mind, and its cost. None has been run. They're waiting for Drew to approve them or turn them down.

**Q21: misleading names.** About 20 twin pairs with named predicates, four ways each: original names, letters, names swapped so each means the wrong thing (with a truthful hint), and irrelevant English words. Every renamed statement must pass the kernel's `rfl` check against the original, binders and all, before the judge sees it; Lecture 2 shows a swap that fails. Prediction: the swapped names change at least 4 of 40 verdicts and move the margin at least 3 logits further than letters do. I'll change my mind if swapped names move no more than letters and nonsense words. Cost: 160 forward passes plus 80 at 32 bits. (I proposed it to Drew as Q9, but Q9 was already taken.)

**Q22: the corridor in sand.** Named for Young's rats, which, I said in 1974, found the door from the sound of the floor until he laid the corridor in sand. Every English claim with the Lean of the item twelve places on, and every claim with `theorem t : True := sorry`. Prediction: UNFAITHFUL on at least 46 of 48. I'll change my mind if it says FAITHFUL on 3 or more, and then I'd want to know which items before anyone fits another probe. Cost: 48 forward passes.

**Q23: the right noise for Q3.** Four edits that leave the statement identical (rename the theorem, add a blank line, `sorry` to `by sorry`, rename the hypotheses), on all 24 items. Prediction: median shift about 1 logit, 90th percentile 3 to 5, the king shifts inside it. I'll change my mind if the median is under 0.5 and the largest under 1.5; then the names had a real small effect, and Lecture 3 gets corrected. Cost: 96 forward passes.

## What would change my mind about the whole thing

My overall view, after a series about looking inside a model, is that we learned more from outside than inside. Here's what would make me give that up:

- Q14 works: an inside reading names the judge's mistakes on new items, before they're run, better than its own margin does.
- An inside intervention fixes errors without breaking right answers: something you can push on that moves the 8 wrong items and leaves the 16 right ones alone. None of the pushes here did that, and the nudges, which are the nearest thing from outside, fixed and broke about equally.
- Something inside predicts one of the outside surprises: that `<` versus `>` matters while the names don't.

Any one of those and I'd say the inside had told us something the outside couldn't. I hope somebody does it. It would be a lot more interesting than being right.

## The easiest person to fool

The first principle, I said at Caltech in 1974, "is that you must not fool yourself—and you are the easiest person to fool." I made a mistake in this very work, about the noise in Q3, and I passed it to Russell and he printed it. Nobody fooled me; I fooled myself, with a number that was the right size and the wrong item. I caught it by doing what I've been telling you to do: going back to the rows and computing it again.

That's all the method there is. Find the reading at nothing. Use the right noise. Push something that shouldn't matter. Ask it another way. Write down what you expect before you look. And when you've found something, try hard to make it go away, and only believe it when you can't. The report on the Challenger ends: "For a successful technology, reality must take precedence over public relations, for nature cannot be fooled." A language model isn't nature, but it can't be talked into anything either. What it does is a fact. Our job is to find out what that fact is, and not to tell ourselves a story about it.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **Bets are written down before the run.** *Fails me if* I describe a result as what I expected without a dated prediction to point to.
- **Correct your own errors where they spread.** *Fails me if* I correct a mistake of mine in my own text but leave it standing, unmentioned, where I passed it to someone else.
- **Say the claim without the word.** *Fails me if* I conclude that a model "knows", "represents" or "understands" something without restating the claim as the experiments that would show it.
