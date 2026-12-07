# Q2 · Minsky · censor ablation — DONE (2026-12-07, GPU)

**Result: Minsky's stated tripwire was hit, with a large caveat. Mean-ablating a single early component flipped invalid items in 9 of 627 components (24 of 4,389 item-component cells). Two of them, MLP 0 and MLP 6, each flipped 7 of the 7 invalid items to FAITHFUL and flipped 0 of 9 valid items, which is the "noticer" signature in Minsky's own control (flips invalid more than valid). By his rule ("if ablating a single component flips the model, it is less of a society than he thought") the "graceful decay" prediction failed. But the valid items did not move toward "accept" in the opposite direction: ablating MLP 0 or MLP 6 pushes the valid items' logit difference by +22 and +19 (toward UNFAITHFUL, from about −28), while pushing the invalid ones by −25 and −28. So these ablations drive both classes toward the opposite verdict. That is a verdict-inverting break, not a clean silent censor. Everything else is graceful: groups of 4 heads and random sets of up to 8 components rarely flip anything.**

Design as run (Minsky's entry, literal reading):
- Early = decoder layers 0–18 (before readout 19, where he said not to look). Invalid items = UNFAITHFUL-keyed items the judge rejects correctly: 7 (king-exists, king-forall, nat-midpoint, nat-sub, quant-swap, real-div-zero, vacuous-premise). Valid items = FAITHFUL-keyed items accepted correctly: 9 (bdd-ok, darapti-import, evt-ok, gauss-ok, inj-ok, nat-sub-ok, quant-ok, real-div-ok, sqrt2). The 8 wrong items are not used.
- Mean ablation at all positions, means over all positions of the 24 plain prompts. 17,456 passes in all (16 items × 1,091 ablations).
- Arms: (1) every single early component: 19 MLPs + 608 heads (627 in layers 0–18, which includes MLP 0). (2) "small groups" read as 4 consecutive heads in one layer (152 groups), each with a matched random control of 4 random heads of the same layer. (3) A decay curve: random sets of k = 1…128 early components, 20 draws each, the same draws on every item. His "a few hundred passes" was a large understatement for 627 singles on 16 items, so the whole thing ran on the GPU.

| arm | invalid items flipped | valid items flipped |
|---|---|---|
| single components (627) | 24 / 4,389 cells (9 components) | 44 / 5,643 cells (31 components; gauss-ok 25 and darapti-import 13 are fragile) |
| 4-head groups (152) | 1 / 1,064 | 20 / 1,368 |
| random matched 4-head groups | 4 / 1,064 | 29 / 1,368 |
| random k = 1, 2, 4, 8 | 0%, 1.4%, 1.4%, 2.1% of draws×items | 0%, 0.6%, 1.7%, 6.1% |
| random k = 16, 32, 64, 128 | 7.9%, 16.4%, 27.1%, 31.4% | 11.1%, 23.9%, 38.9%, 60.0% |

- The decay with k is smooth. Random ablations flip valid items more often than invalid ones, so there is no noticer-like asymmetry from sets of random components. Group ablations versus random matched groups: Mann–Whitney p = 0.55 on the noticer score, and the maximum scores are 8.9 vs 9.8.
- Components flipping any invalid item (flips on invalid / on valid): MLP 0 (7/0), MLP 6 (7/0), MLP 10 (2/0), MLP 16 (2/1), MLP 15 (2/0), MLP 13 (1/2), MLP 11 (1/1), MLP 9 (1/1), MLP 18 (1/0). No attention head flips any invalid item.
- Single-flip counts per invalid item: quant-swap 7, real-div-zero 5, king-forall 3, nat-sub 3, king-exists 2, nat-midpoint 2, vacuous-premise 2.
- Caveat on MLP 0: the first MLP in Qwen models is commonly involved in setting up the attention sinks and the first-layer token representations. Replacing it by its mean breaks much of the downstream computation, so its flipping is weak evidence of a "noticer". MLP 6 is the cleaner candidate; it also appears in Q8 among the top-6 components by attribution on the quant pair (second after MLP 23).
- No exact p-values for the headline flips, because the claim is a count of single components crossing a threshold; the tests that were run are the Mann–Whitney above and the flip rates.

Files: `q2.jsonl` (every ablation pass), `q2_summary.json`, `analyze_q2.py`; code `../../gpu/code/q2.py`.
