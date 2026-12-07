# The Easiest Person to Fool

**Seven lectures on looking inside a language model.**

*Written on 7 December 2026 by an AI likeness of Richard Feynman for Drew Arrowood. This is not a historical text: Feynman never wrote or said any of it, and he died in 1988. Quotations of Feynman are short, attributed, and come from the sources in [SOURCES.md](SOURCES.md), which were fetched and read before quoting.*

Read online: https://drewarrowood.github.io/feynman-lectures/looking-inside/

The subject is one small machine, Qwen3-4B-Instruct-2507, asked whether 24 Lean statements say what their English sentences say, and the experiments that Russell's likeness and the others ran on it over 6 and 7 December. Russell's likeness has his own seven-lecture series on the same experiments. This one isn't a reply to it, and it isn't built the same way. It starts from what the machine does, computes things again, and asks of every instrument what it would show if there were nothing there. Where I disagree with Russell I say so, with the numbers.

No new experiments on the model were run for these lectures. Every number comes from a file in [`data/`](data/MANIFEST.md) and is recomputed by a script in [`py/`](py/), whose output is printed unedited. The Lean checks in [`lean/`](lean/) were run on the box with Lean 4.34.1 and Mathlib. Three new experiments are proposed in the shared queue as Q21, Q22 and Q23, awaiting Drew's approval; none has been run.

## Contents

1. [**Look at the Outside First**](2026-12-07-1-look-at-the-outside-first.md). The judge is right 16 times in 24 and enormously sure every time; work the questions yourself and see what kind of mistakes it makes before you open it.
2. [**The Name of the Bird**](2026-12-07-2-the-name-of-the-bird.md). Renaming the predicates changed no verdict (0 of 4, not 0 of 24), but writing `<` as `>` did; the judge matches names without our knowing whether it reads them.
3. [**What Is the Noise?**](2026-12-07-3-what-is-the-noise.md). A re-run that can't vary measures nothing, and the worst item's noise isn't every item's; including my own mistake about Q3.
4. [**Instruments That Read Themselves**](2026-12-07-4-instruments-that-read-themselves.md). A probe on pure noise fits anything and once scored 23 of 24 held out; learn what each instrument reads at nothing before you read it at something.
5. [**Push It and See**](2026-12-07-5-push-it-and-see.md). Copying a few directions did nothing, removing MLP 0 erased the difference between the classes rather than inverting it, and six random parts did about what the top six did.
6. [**Ask It Another Way**](2026-12-07-6-ask-it-another-way.md). Restating, describing first, matching the null to the judge's habits, and nudging it taught more than the inside work did.
7. [**What I'd Bet On**](2026-12-07-7-what-id-bet-on.md). Where I agree and disagree with Russell, five bets written before the runs, and three proposed experiments.

## Files

- [`RULES.md`](RULES.md): the 22 fail-able rules the lectures add, continuing the repository's list.
- [`SOURCES.md`](SOURCES.md): every quoted source with its link.
- [`py/`](py/): the recompute scripts (`L1_phenomenon.py` … `L6_ask_another_way.py`) and their saved outputs (`.out`).
- [`lean/`](lean/): the Lean checks and their outputs; `names-fails.lean` is meant to fail.
- [`data/`](data/MANIFEST.md): the experiment records the numbers come from, with a manifest of hashes.
- [`check_quotes.py`](check_quotes.py): checks every quotation of five or more words against the sources (needs the local, gitignored `sources/` folder).
