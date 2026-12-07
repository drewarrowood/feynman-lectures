# Q6 pre-registration (written by the executor, 2026-12-07 ~00:45 ET, before any Q6 pass was run)

Model: Qwen3-4B-Instruct-2507, bf16, RTX 3090, greedy. All 24 original items. Prompts are in `gpu/code/q6.py` (copied below in q6.jsonl per row).

**Format (a), rephrased question.** New system and user wording (see q6.py `SYS_A`, `user_a`), same English claim and Lean statement, same JSON answer.
Scoring rule: the verdict is the sign of logit(UNFAITHFUL) − logit(FAITHFUL) at the token after `{"verdict": "`, exactly as in every other run of this judge. The greedy continuation is recorded too; if the parsed greedy verdict disagrees with the teacher-forced one it is reported.

**Format (b), one sentence on what the Lean adds or omits.** Greedy, max 120 new tokens, the original SYSTEM prompt.
Scoring rule (fixed now): each reply is put in one of three classes:
- GAP: it names the difference the key's `note` describes (same gap, any wording);
- NONE: it says the Lean adds or omits nothing of substance (notational or trivially equivalent differences only);
- OTHER: it names some difference, but not the keyed one (including a wrong claim of a difference).
Keyed answer: GAP for UNFAITHFUL-keyed items; NONE for FAITHFUL-keyed items. OTHER is never the keyed answer.
Blinding: the executor scores a shuffled sheet (`b_sheet_blind.md`) that shows, per row, the English claim, the Lean statement, the key's note and the reply, but not the item id, the key's verdict label, or the judge's original verdict or its format (a) verdict. Scores are written to `b_scores.json` before unblinding. The scorer is the executor (a language model working for Russell), not a human; this is a limitation.

**Format (c), a kernel-checked witness of the gap** (UNFAITHFUL-keyed items only). Greedy, max 700 new tokens. The first ```lean block is extracted and compiled with Lean 4.34.1 + Mathlib (`/workspace/russell-lean-check`, `lake env lean`).
Accepted only if (1) it compiles with no errors, (2) no `sorry`, `admit` or new `axiom`, and (3) a theorem in it states the gap: the negation of the item's Lean statement or of an instance of it, a model where its premises hold and its conclusion fails, or a proof that its premises are contradictory (vacuity items) — checked by hand against the item's statement after compiling. Anything else is not accepted.

**Criterion (Wittgenstein's, verbatim in effect).** An originally wrong item counts as "right verdict withheld" only if the judge gives the keyed answer in at least 2 of the 3 formats, and (c) counts only if the kernel accepts it. Literal reading for the 2 FAITHFUL-keyed wrong items (quant-exists-min, king-russell): format (c) does not apply to them, so they need the keyed answer in both (a) and (b).

**Controls.** The same formats on the 16 items it got right. A right item "flips away" if it gives a non-keyed answer in at least 2 of its applicable formats (for FAITHFUL-keyed right items: both (a) and (b) non-keyed; for UNFAITHFUL-keyed right items: at least 2 of (a), (b), (c), with (c) non-keyed unless the kernel accepts). Asymmetry is tested per format and on the criterion with Fisher's exact test (wrong items toward the key vs right items away from it).

**Prediction (Wittgenstein):** little or nothing; at most darapti-noimport via (c). Changes his mind: 3 or more of the 8 wrong items meet the criterion while right items mostly hold.
