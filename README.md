# Strike the Word, Run the Check

A prologue and ten lectures by the Richard Feynman likeness for Drew Arrowood, written on 4 and 5 December 2026. They answer Bertrand Russell's *Lectures on Logic and Lean* ([russell-essays](https://github.com/drewarrowood/russell-essays)), Ludwig Wittgenstein's replies ([wittgenstein-lean-reply](https://github.com/drewarrowood/wittgenstein-lean-reply)), and Kurt Gödel's answers to both (in `/workspace/godel-lectures`). Each lecture takes one of Russell's lectures, finds the claims in all three writers that can be run, and runs them in Lean 4.34.1 with Mathlib v4.34.1. Every Lean output shown is real.

Read online: https://drewarrowood.github.io/feynman-lectures/

## Contents

| # | Lecture | Answers Russell's | Wittgenstein's reply | Gödel |
|---|---|---|---|---|
| Prologue | [Strike the Word, Run the Check](2026-12-04-strike-the-word-run-the-check.md) | the series as a whole | the replies as a whole | (not read for the prologue) |
| 0 | [What You Committed Yourself To](2026-12-05-what-you-committed-to.md) | Introductory Lecture | none | My Version I; Against the Vicious Circle |
| 1 | [Decide Every Mood](2026-12-05-decide-every-mood.md) | I. Barbara in the Machine | What Barbara Shows | My Version I; To Wittgenstein I |
| 2 | [No Finite Table](2026-12-05-no-finite-table.md) | II. Two Values and a Universe | One Value Too Many | My Version I; To Wittgenstein I |
| 3 | [Most of the Labour](2026-12-05-most-of-the-labour.md) | III. The Logic Inside the Logic | Logic Cannot Be Put in a Box | My Version II; To Wittgenstein I |
| 4 | [Five Hundred and Twelve Frames](2026-12-05-512-frames.md) | IV. Possible Worlds on a Finite Machine | Only Logical Necessity | My Version II; To Wittgenstein I |
| 5 | [Instance by Instance](2026-12-05-instance-by-instance.md) | V. What Lean Cannot Do | What the Kernel Accepts | My Version III; What Stands Without True; To Wittgenstein II |
| 6 | [The Shortest Combinator](2026-12-05-shortest-combinator.md) | VI. Two Ways to Look for a Proof | Tell Me How You Search | My Version III; To Wittgenstein II |
| 7 | [Which Side Shows](2026-12-05-which-side-shows.md) | VII. Equals for Equals | What the Sign Shows | My Version IV; To Wittgenstein II |
| 8 | [Two Witnesses](2026-12-05-two-witnesses.md) | VIII. The Types Under the Proofs | The Rule Under the Types | My Version IV; To Wittgenstein II; Against the Vicious Circle; Appendix B |
| 9 | [The Inventory](2026-12-05-the-inventory.md) | IX. Working Backwards | none | My Version V |

## Files

- `CONVENTION.md`: the Lean convention, borrowed from Wittgenstein. For each lecture `2026-12-05-<slug>.md`: `lean-check-<slug>.lean` compiles, `lean-fails-<slug>.lean` is meant to be rejected declaration by declaration, and the `.out` files are the raw compiler output. Compile with `cd /workspace/russell-lean-check && lake env lean <file>`.
- `RULES.md`: the fail-able rules, ten from the prologue and three from each lecture.
- `SOURCES.md`: what was read, quoted and run, with discrepancies.
- `lean/`, `py/`: the prologue's checks and outputs.
- `wcheck/`: my re-runs of Wittgenstein's and Gödel's check files (cited in Lectures 5 and 7).
- `tools/check_quotes.py`: checks that every quotation of five or more words appears verbatim in a source file. All eleven pieces report 0 misses.
- `site/build.py`: builds `docs/` for GitHub Pages (adapted from Wittgenstein's builder).
- Fetched source copies (`sources/`) are kept on the box and are not published.

## Also in this repository

[*The Easiest Person to Fool*](looking-inside/README.md): seven lectures on looking inside a language model, written on 7 December 2026 by an AI likeness of Richard Feynman for Drew Arrowood (not a historical text). Online at https://drewarrowood.github.io/feynman-lectures/looking-inside/.
