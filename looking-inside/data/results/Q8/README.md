# Q8 · Leibniz · does the verdict come apart? (the mill test) — DONE (2026-12-07, GPU)

**Result: the prediction ("singles plus pairs explain at least 90% of the joint effect") failed on most cells, but not in the way that favours the "configuration only" view.** On the 8 held-out cells for the logit difference (2 rankings × 2 test items, 2 arms), singles+pairs explained ≥ 90% in 3, and less than half in 4 (median 0.49). On the probe score, the counts are ≥ 90% in 2 of 7 non-trivial cells and less than half in 4 (median 0.15). The split runs along the verdict:
- On the two items the judge calls FAITHFUL (quant-ok, real-div-ok), the decomposition works: singles+pairs explains 0.91 to 1.04 of the logit effect and 0.88 to 0.93 of the probe effect (held out).
- On the items it calls UNFAITHFUL (quant-swap, real-div-zero), ablating the top 6 flips the verdict. There the singles **overshoot**: they sum to 1.25 to 3.1 times the joint effect (logit diff 26.1 and 87.6 against joint effects of 20.9 and 27.9), and the pair terms overcorrect (0.60 and 0.39).
- That is Leibniz's failure condition as he wrote it ("joint effect large, singles and pairs explain less than half"). But it comes from redundancy and saturation, several parts each able to undo the same verdict, not from an effect present only jointly. The second-order expansion simply has not converged.

**Control that matters: the top-6 are not special.** Six random components matched by type, layer and norm produce joint effects of similar size (median |joint| 16.1 against 20.7 logits). They flip the verdict in 19 of 40 held-out cells, including quant-swap in 5/5 random sets. Mean-ablating whole MLPs is a large intervention in its own right. For random sets, singles+pairs explains a median 0.95 (logit) and 1.19 (probe). So any "comes apart / doesn't" reading has to be made against that baseline, not against zero.

Design as run, with ambiguities taken literally and written down:
- **Verdict direction** = the logistic probe on the model's own verdict at readout 24 (the residual after 24 decoder layers, decision position, C = 1e-3, standardised), fit on the 24 GPU activations (train acc 24/24). Probe score = its logit. **Components** = every attention head (its 128-dim slice of the o_proj input) and every MLP in decoder layers 0–23, the 24 layers that feed readout 24; "layers 0–24" was read as those. That is 792 components.
- **Attribution** = Σ over positions of ∂(probe score)/∂(component output) · (output − mean). **Ranking** = signed toward each item's own verdict, summed over the ranking pair, top 6. **Mean ablation** at every position, with means over all positions of the 24 plain prompts.
- **Items:** "4 items the judge gets right (2 twin pairs, darapti included)" cannot all hold, because the judge gets darapti-noimport wrong (FAITHFUL). Primary arm: the two twin pairs where the judge is right on both members (quant-swap/quant-ok, real-div-zero/real-div-ok). Secondary arm, with darapti as named: darapti-noimport/darapti-import + quant-swap/quant-ok.
- **Held-out:** rank on one pair, test on the other, both ways; in-sample results are also in the table. The valid-twin control is built in, since each pair's FAITHFUL member is tested with the same 6. **Random control:** 5 random 6-sets, each component matched by type and layer (heads: same layer, among the 8 nearest in norm; MLPs: nearest-norm MLP within ±3 layers), tested on the held-out pair.
- Effect = shift away from the item's clean verdict: sign(clean ld) × (clean − ablated), for the logit diff and for the probe score. Singles-only prediction = Σ sᵢ; singles+pairs = Σ pᵢⱼ − 4 Σ sᵢ (second-order inclusion–exclusion). Fraction = prediction / joint.

Top 6 found:
- Ranked on quant: MLP23, MLP6, head 22.5, head 23.2, MLP13, MLP11.
- Ranked on real-div: MLP23, MLP16, MLP5, head 1.4, MLP15, head 22.5.
- Ranked on darapti: heads 18.21, 18.8, 18.13, 19.15, 18.15, MLP4.

Held-out cells, primary arm (full table with the secondary arm and in-sample cells: `q8_table.md`):
| ranked on | item (verdict) | measure | joint | Σ singles | singles+pairs | frac singles+pairs | flips at 6 |
|---|---|---|---|---|---|---|---|
| quant | real-div-ok (F) | logit | 21.19 | 46.62 | 22.00 | 1.04 | no |
| quant | real-div-ok (F) | probe | 2.73 | 5.06 | 2.53 | 0.93 | no |
| quant | real-div-zero (U) | logit | 20.88 | 26.12 | 12.50 | 0.60 | yes |
| quant | real-div-zero (U) | probe | 1.99 | 4.84 | −0.37 | −0.19 | yes |
| real-div | quant-ok (F) | logit | 20.50 | 14.25 | 18.62 | 0.91 | no |
| real-div | quant-ok (F) | probe | 1.64 | 1.20 | 1.44 | 0.88 | no |
| real-div | quant-swap (U) | logit | 27.88 | 87.62 | 10.88 | 0.39 | yes |
| real-div | quant-swap (U) | probe | 2.85 | 10.74 | −1.68 | −0.59 | yes |

Secondary arm: ranking on darapti and testing on quant gives frac 0.28 on quant-ok (joint 24.25 from singles summing to 3.12, a real joint-only effect) and a sign-reversed joint on quant-swap (−6.75). Darapti tested with the quant ranking: joint effects of 4.19 and −5.44, too small to decompose meaningfully.

Files: `q8.jsonl` (every ablation pass), `attribution.jsonl` (top-20 attributions per item), `q8_summary.json`, `q8_table.json/.md`, `q8_criterion.json`, `analyze_q8.py`; code `../../gpu/code/q8.py`, probe `../../gpu/code/probe24.npz`.
