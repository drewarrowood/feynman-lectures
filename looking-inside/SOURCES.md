# Sources for *The Easiest Person to Fool*

Everything quoted in the seven lectures was fetched and read on 7 December 2026 (America/New_York) before it was quoted. Copyrighted texts are **not** copied into this repository. They're linked here, and the local copies the quote checker reads are kept on the box in `looking-inside/sources/`, which is gitignored. Short attributed quotations only. No page numbers are given anywhere in the series, so no edition is needed for one.

`python3 check_quotes.py` checks that every quotation of five or more words in the lectures appears word for word (after normalising dashes, quote marks and spacing) in one of these sources or in the experiment records under `data/`. Last run: 0 unmatched.

## Feynman texts

| Source | Fetched from | Quoted in |
|---|---|---|
| "Cargo Cult Science", Caltech commencement address, 1974 | https://calteches.library.caltech.edu/51/2/CargoCult.htm | L1 (the Cornell rat experiment, "you must not fool yourself"), L3 (Millikan), L4 (the wooden headphones; "They're doing everything right…"), L7 (Young's corridor in sand; the first principle) |
| "What Is Science?", NSTA address, 1966, as printed by the Feynman estate | https://feynman.com/science/what-is-science/ | L2 (the brown-throated thrush; "There is a difference between the name of the thing and what goes on."; "Without using the new word…") |
| *The Feynman Lectures on Physics*, Vol. I, ch. 6, "Probability" (online edition) | https://www.feynmanlectures.caltech.edu/I_06.html | L1 ("we have no reason to suspect the honesty of the coin"; the 1/(2√N) rule of thumb, recomputed, not quoted) |
| "Personal Observations on Reliability of Shuttle", Appendix F of the *Report of the Presidential Commission on the Space Shuttle Challenger Accident*, vol. 2, 1986 | https://history.nasa.gov/rogersrep/v2appf.htm | L7 (erosion as a clue; Russian roulette; the curve-fitted model and "believing the answer"; "nature cannot be fooled") |

## Papers on interpretability (quoted from their arXiv abstracts)

| Paper | Link | Quoted in |
|---|---|---|
| Hewitt and Liang, "Designing and Interpreting Probes with Control Tasks" (2019) | https://arxiv.org/abs/1909.03368 | L4 ("can only be learned by the probe itself"; "selective") |
| Heap et al., "Automated Interpretability Metrics Do Not Distinguish Trained and Random Transformers" (2025) | https://arxiv.org/abs/2501.17727 | L4 |
| Sutter et al., "The Non-Linear Representation Dilemma: Is Causal Abstraction Enough for Mechanistic Interpretability?" (2025) | https://arxiv.org/abs/2507.08802 | L4, L5 |

## Russell's likeness, *Looking Inside* (the series this one argues with)

- Repository: https://github.com/drewarrowood/russell-essays. Lectures I–VII are the files `2026-12-07-L1-…` to `2026-12-07-L7-…` and the series page `2026-12-07-looking-inside-lectures.md`, read at commit `2e47a30` (the corrected version of 7 December).
- The sentence quoted in Lecture 2 as first published is from commit `d91ff5e`, file `2026-12-07-L7-what-would-change-my-mind.md` (before the corrections in `2e47a30`).
- Published pages: https://drewarrowood.github.io/russell-essays/

## Experiment records

All in [`data/`](data/MANIFEST.md), copied on 7 December 2026 from the shared experiment folder on the box. The queue of proposed and finished experiments, including my Q21–Q23, is copied as [`data/QUEUE-snapshot-2026-12-07.md`](data/QUEUE-snapshot-2026-12-07.md). The judge's replies quoted in Lecture 6 are in `data/results/Q6/q6.jsonl`.

## Not used

Nothing from the unauthorised archive.org upload of Kary Mullis's *Dancing Naked in the Mind Field*. Minsky appears only as the name on his likeness's queue entries (Q1, Q2, Q18–Q20), and only for the work.
