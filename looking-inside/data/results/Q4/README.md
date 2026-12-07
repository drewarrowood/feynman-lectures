# Q4 · von Neumann · independent second channel — DONE (2026-12-07, box CPU, cached activations, no new passes)

**Result: underpowered, as predicted. One of the six pre-specified probes (end of prompt, layer 19) separates the judge's right from wrong items better than chance: AUROC 0.766, permutation p = 0.026, and Fisher p = 0.021 for "judge wrong" vs "probe says right". Neither survives correction for six probes (Bonferroni about 0.15 and 0.13). The probe's advantage over the margin baseline is +0.23 AUROC, but the bootstrap 95% CI [−0.04, +0.50] includes 0. von Neumann's mind-changing result (beats the margin baseline on held-out pairs, with uncorrelated misses) is not established. His prediction held.**

Data: /workspace/fidelity-interp/acts/qwen3-4b (CPU bf16 run, 24 items). Target = judge correct (verdict = Lean key): 16 right, 8 wrong.
Probe: the house probe from analyze.py (L2 logistic, C = 1e-3, balanced, standardised), leave-one-group-out over the 13 category groups, so twins never straddle train and test.
Layers 12/19/27 were fixed by the proposer. Literal reading: both cached positions are reported, h0 (end of prompt) and h1 (decision position), and none is picked after the fact, so 6 probes in all.
Controls: 2000 label shuffles (the whole LOGO pipeline is refit for each); 2000 random unit directions on the standardised states; the margin baseline (|logit diff|, raw and as a LOGO logistic); bootstrap over groups for probe − margin.

| probe | AUROC | acc | perm p | p vs random dirs | AUROC − margin(LOGO) [95% CI] | P(wrong ∧ probe "right") vs P(wrong)·P("right") | Fisher p (2-sided) | routing acc @25% / @50% abstain |
|---|---|---|---|---|---|---|---|---|
| h0 L12 | 0.664 | 0.667 | 0.120 | 0.139 | +0.13 [−0.14, 0.39] | 0.167 vs 0.222 | 0.363 | 0.722 / 0.750 |
| **h0 L19** | **0.766** | **0.792** | **0.026** | **0.021** | +0.23 [−0.04, 0.50] | **0.083 vs 0.208** | **0.021** | 0.722 / **0.917** |
| h0 L27 | 0.719 | 0.667 | 0.047 | 0.060 | +0.19 [0.00, 0.35] | 0.167 vs 0.222 | 0.363 | 0.778 / 0.750 |
| h1 L12 | 0.477 | 0.625 | 0.467 | 0.585 | −0.05 [−0.38, 0.16] | 0.208 vs 0.236 | 0.647 | 0.722 / 0.667 |
| h1 L19 | 0.648 | 0.625 | 0.124 | 0.119 | +0.12 [−0.12, 0.29] | 0.125 vs 0.181 | 0.390 | 0.722 / 0.833 |
| h1 L27 | 0.703 | 0.625 | 0.061 | 0.060 | +0.17 [−0.06, 0.38] | 0.208 vs 0.236 | 0.647 | 0.722 / 0.833 |
| margin baseline | 0.625 raw / 0.531 LOGO | 0.583 | — | — | — | 0.167 vs 0.194 | 0.673 | 0.667 / 0.667 |

No routing: accuracy 0.667 (16/24). Routing abstains on the k items the probe most doubts (6 or 12 items), and scores the rest.

Reading it:
- The "number that matters" (1) is P(judge wrong AND probe says right) against the product. Below the product, the probe tends to flag the judge's errors; equal to it, the probe's errors are independent of the judge's. At h0 L19 the joint is 0.083 against 0.208: the probe called 2 of the 8 errors "right" and 13 of the 16 correct items "right".
- With 8 errors, a single item moves every number by 0.04 to 0.125. The probe at h0 L19 correlates with the margin at r = 0.38, at h0 L27 at r = 0.47.
- Caveat on the margin baseline: it uses the CPU logit difference, whose gauss-offbyone value (−25.5) is a bf16 outlier; fp32 gives −13.0 (see ../repro).
- Needs more items (BRLR-15) before this can say anything firm.

Files: `q4.py`, `q4_results.json` (everything above, plus held-out P(correct) per item per probe), `q4_items.jsonl`.
