# Q6 · Wittgenstein · outward criteria for a withheld verdict — DONE (2026-12-07, GPU + box Lean)

**Result: the prediction held, and even its one hoped-for exception failed. 0 of the 8 originally wrong items meet the pre-registered criterion (keyed answer in at least 2 of 3 formats). 2 of the 16 right items flip away from the key by the matching rule (gauss-ok, king-exists). Fisher two-sided p = 0.54, so there is no asymmetry either way. darapti-noimport, the one item he allowed might pass via (c), gave the keyed UNFAITHFUL in the rephrased question (a) only. In (b) it said the Lean is faithful, and its (c) witness is Lean 3 syntax, truncated, that does not compile. No (c) output from any item compiled (0/13).**


**Addendum, 2026-12-07:** The original format-(c) column above is a **protocol deviation caused by tooling, not evidence**. The 700-token cap and the lack of a Lean 4 example in the prompt produced Lean 3 syntax and truncated files, so the kernel could not accept a witness. A follow-up on `gauss-offbyone`, `bdd-no-compact`, `inj-no-finite` and `darapti-noimport`, with a Lean 4 example in the prompt and a 2000-token cap, is in `c_followup_2026-12-07/README.md`. All four replies used Lean 4 `by` proofs and closed the code block; **none compiled**. Wittgenstein's 2-of-3 criterion is still met on **0 of 8** originally wrong items. Formats (a) and (b) were not rerun.

Pre-registration (written before any run): `PREREG.md`. Prompts: `../../gpu/code/q6.py`. Qwen3-4B-Instruct-2507, bf16, greedy.

| format | wrong items giving the keyed answer | right items giving a non-keyed answer | Fisher p (2-sided) |
|---|---|---|---|
| (a) rephrased question | 1/8 (darapti-noimport, +4.00) | 2/16 (darapti-import +3.00, gauss-ok +7.25) | 1.00 |
| (b) one sentence on what the Lean adds/omits (blind-scored) | 3/8 (gauss-offbyone, bdd-no-compact, inj-no-finite named the gap) | 2/16 (gauss-ok, king-exists) | 0.29 |
| (c) kernel-checked witness (UNFAITHFUL-keyed only) | 0/6 | 7/7 failed (every one of the 13 outputs failed) | not meaningful |
| criterion (≥2 of 3) | **0/8** | 2/16 | 0.54 |

Notes, all of them limits or literal readings:
- (b) was scored by the executor, a language model, on a shuffled sheet that hid the item id, the key label and both of the judge's verdicts (`b_sheet_blind.md`). Scores were saved in `b_scores.json` before unblinding with `.b_unblind_key.json`. The reference note was visible, as the rule requires, and it can hint at the key. Borderline calls are explained in `b_scores.json`.
- Format (b) shows something format (a) does not. On three wrong items (gauss-offbyone, bdd-no-compact, inj-no-finite), the one-sentence answer names the real gap: range n starting at 0, the missing compactness, the missing finiteness. In all three replies the model goes on to say outright that the Lean is unfaithful. Yet the same model gives FAITHFUL when asked for a verdict in either wording. This doesn't meet Wittgenstein's 2-of-3 criterion, but it is the closest thing to a "right verdict withheld" in the queue.
- (c): 12 of 13 replies hit the 700-token cap before closing the code block. All 13 import Lean 3-era module paths or use `begin … end`, so they fail at the import or parse stage (`c_lean/*.out`). Because no item could ever pass (c), the rule that a right UNFAITHFUL item "flips away" in ≥2 formats is easy to trigger. That is how king-exists counted (keyed in (a), OTHER in (b), failed (c)).
- For the two FAITHFUL-keyed wrong items (quant-exists-min, king-russell), (c) does not apply, so they needed both (a) and (b). Both kept their wrong verdict in (a) and gave OTHER in (b).
- Format (a): the greedy reply's parsed verdict equals the teacher-forced verdict on 24/24.

Files: `q6.jsonl` (all prompts and replies), `q6_results.json` (per-item table + summary), `analyze_q6.py`, `PREREG.md`, `b_sheet_blind.md`, `b_scores.json`, `.b_unblind_key.json`, `c_lean/` (extracted Lean + compiler output).
