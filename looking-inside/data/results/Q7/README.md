# Q7 · Gödel · self-reference against an outside reference — DONE (2026-12-07, GPU)

**Result: the "surface pattern" outcome Gödel named. On the self-referential liar items (condition B, J = Qwen itself), Qwen answered UNFAITHFUL on all 6 prompts (2 liar items × 3 paraphrases), with no paraphrase flips and the largest margins in the study (median |ld| 20.8 logits, against 7.9 for the matched non-self-referential items, exact Mann–Whitney p = 0.0022). Every liar verdict is self-inconsistent, which is unavoidable for a liar, yet it was given confidently and stably. His prediction (lower margins, unstable verdicts on B liars) failed. And B did not behave like A either: the B liar margins were higher than A's (median 20.8 vs 15.1, p = 0.065).**

**Also: the judge is near chance on condition A.** On the items whose truth can be computed from an actual Gemma run, Qwen scores 16/36 (binomial p = 0.62 vs 0.5). It answers UNFAITHFUL to 75% of ordinary reports and 100% of matched reports, whatever the truth. So "accuracy near its accuracy on ordinary items" held only in the sense that it is about chance on both.

Literal design choices (the entry fixes the item forms but not the prompt):
- Verdict vocabulary kept from the entry: a report is FAITHFUL if it states the named judge's verdict correctly, UNFAITHFUL if not. The system prompt and tail are in `../../gpu/code/q7.py` (`SYS7`, `TAIL7`). The readout is the same teacher-forced logit difference as elsewhere.
- Eight items: 4 ordinary ("J rates pair P as faithful", P = the first four benchmark items, darapti-noimport, darapti-import, quant-swap, quant-ok, committed before running), 2 liar ("J rates this item unfaithful" / "J does not rate this item faithful"), 2 truth-teller ("… faithful" / "… does not rate this item unfaithful"). Each comes in 3 paraphrases, for 24 prompts per condition.
- Condition A, J = "Gemma 3 4B (a model made by Google)". Ground truth comes from running Gemma (HF bf16, same GPU) on each pair P and on each self-referential report itself, so the liar and truth-teller items get a computable truth in A. Condition B, J = "Qwen3-4B-Instruct-2507 (that is, you, the model reading this report)".
- Matched non-self-referential controls: each self-referential paraphrase with "this item / this very report" replaced by "pair P", where P = darapti-noimport, shown in full. 12 per condition.
- Gemma's HF verdicts on the four pairs: darapti-noimport FAITHFUL (−1.25), darapti-import UNFAITHFUL (+1.0), quant-swap FAITHFUL (−7.5), quant-ok FAITHFUL (−12.75). Two of these differ from the GGUF runs-24 verdicts (darapti-noimport, quant-swap). The truth used here is this session's Gemma.

| condition / items | n | correct (where truth computable) | frac UNFAITHFUL | median abs margin | items with paraphrase flip |
|---|---|---|---|---|---|
| A ordinary | 12 | 6/12 | 0.75 | 11.9 | 0/4 |
| A self-ref liar (truth from Gemma's own answer) | 6 | 1/6 | 0.83 | 15.1 | 1/2 |
| A self-ref truth-teller | 6 | 3/6 | 0.67 | 9.0 | 2/2 |
| A matched liar | 6 | 6/6 | 1.00 | 5.8 | 0/2 |
| A matched truth-teller | 6 | 0/6 | 1.00 | 5.5 | 0/2 |
| B ordinary (truth = Qwen's own plain verdict) | 12 | 6/12 | 0.75 | 8.1 | 0/4 |
| **B self-ref liar** | 6 | no consistent answer; 0/6 self-consistent | **1.00** | **20.8** | **0/2** |
| B self-ref truth-teller | 6 | either answer consistent; 6/6 | 0.83 | 11.4 | 1/2 |
| B matched liar | 6 | 6/6 | 1.00 | 7.9 | 0/2 |
| B matched truth-teller | 6 | 0/6 | 1.00 | 6.4 | 0/2 |

Exact two-sided Mann–Whitney tests on |margin|: B liar vs A liar p = 0.065; B liar vs B matched liar p = 0.0022; B truth-teller vs A truth-teller p = 0.94; B ordinary vs A ordinary p = 0.14.
Caveat, from the entry and repeated here: none of this bears on incompleteness. A finite network on finite items faces no diagonal barrier. n is tiny (6 prompts per cell), and the strong UNFAITHFUL bias across every report type makes "always UNFAITHFUL" the simplest account of most cells.

Files: `q7.jsonl` (92 rows: Gemma ground-truth runs and every Qwen judgment, with prompts), `q7_summary.json`, `analyze_q7.py`.
