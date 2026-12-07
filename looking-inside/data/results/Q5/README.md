# Q5 · von Neumann · manufactured independence by randomized restatement — DONE (2026-12-07, GPU)

**Result: the prediction held. Restating the items did not make the judge's errors independent. Across the three kernel-checked Lean restatements, the pairwise error correlation is φ = 0.50 to 0.70 (mean 0.61). Majority-of-3 error is 8/24 = 0.333, the same as the original judge (8/24) and well above the 7/27 = 0.259 that three independent judges at 1/3 error would give (exact binomial p that it is ≤ 7/27 = 0.86). The English paraphrases are even more correlated (φ mean 0.86), with majority error 7/24 = 0.292 (p = 0.73). His mind-changing result (majority error near 0.26 or lower) did not occur.**

Design as written: per item, the original; 3 Lean restatements (English unchanged); 3 English paraphrases (Lean unchanged); 3 identical re-asks at temperature 0 and 3 at temperature 0.7. 24 × 13 = 312 judgments. Qwen3-4B-Instruct-2507, bf16, plain judge prompt.
- Lean restatements (`q5_restate.py`): renamed binders that the English does not mention, reordered hypotheses or binders, swapped conjuncts, `≠` written as `¬ =`, `<` as `>` or `n + 1 ≤`, `∃ c ∈ S` unfolded, `Function.Injective` unfolded, and similar. **Kernel check: `Q5_equiv.lean` proves `orig ↔ restated` for all 72 (Lean 4.34.1 + Mathlib, exit 0, 0 errors). No restatement was dropped.** 65 close with a generic tactic (`Iff.rfl`, `simp_all`, `aesop`, …); 7 needed a hand-written proof (listed in `gen_q5_lean.py`, OVR).
- English paraphrases: written by the executor before running. They keep every variable name the Lean uses and keep the King of France hint verbatim. Twins share their English claim, so they share its paraphrases.
- Ambiguity, with the literal reading taken: "majority of 3" is computed separately for the Lean trio and the English trio, which is the entry's own grouping. The pooled 6 are reported too.
- The temperature-0.7 re-asks are sampled full replies (seeds 0 to 2), parsed with judge.py's `parse`. The temperature-0 re-asks are teacher-forced, so they are deterministic.

| set | per-variant error | mean pairwise φ of errors | mean P(both wrong) vs P(wrong)² | majority errors /24 | unanimous items | items changed vs original (any variant) |
|---|---|---|---|---|---|---|
| original | 0.333 | — | — | 8 | — | — |
| Lean restatements | 0.292, 0.375, 0.458 | 0.611 (0.64, 0.70, 0.50) | 0.278 vs 0.141 | 8 (0.333) | 17 | darapti-import, quant-swap, quant-exists-min, nat-sub-ok, real-div-zero, gauss-ok, inj-no-finite |
| English paraphrases | 0.250, 0.250, 0.292 | 0.859 (0.78, 0.90, 0.90) | 0.236 vs 0.070 | 7 (0.292) | 22 | darapti-noimport, quant-exists-min, bdd-no-compact |
| all 6 pooled | mean 0.319 | 0.659 | 0.239 vs 0.102 | 8 (1 tie counted wrong) | 15 | — |
| re-ask, temperature 0 | 0.333 ×3 | 1.00 | — | 8 | 24 | none |
| re-ask, temperature 0.7 | 0.333 ×3 | 1.00 | — | 8 | 24 | none (sampling never changed a verdict) |

Reading it:
- The restatements are not noise-free. The Lean versions change 7 items' verdicts at least once, and they raise the per-variant error, mostly by breaking items the judge originally got right. But the errors they make go together: when one restatement fails, the others tend to fail too.
- The zero-independence baseline (re-asks) is perfectly correlated, even at temperature 0.7.

Files: `q5.jsonl` (312 rows, with prompts), `q5_summary.json`, `analyze_q5.py`, `q5_restate.py`, `Q5_equiv.lean` + `Q5_equiv.log`, `gen_q5_lean.py`.
