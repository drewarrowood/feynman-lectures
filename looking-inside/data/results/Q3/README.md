# Q3 · Feynman · predicate renaming — DONE (2026-12-07, GPU)

**Result: no verdict moved. 0 of 24 items changed verdict under either renaming; on the 4 items that actually had names to rename, the margin shifts (−3.75 to +2.25 logits) are about the size of bf16 numeric noise (up to ~3–4 logits). Feynman's prediction for a faithful judge (keeps every verdict) held, and the gradient×input reading that king-russell would move toward FAITHFUL did not: it moved 0.75 and 1.75 logits that way but stayed UNFAITHFUL (+15.25, +14.25). By his own rule, the name attribution was a bystander. The extension to the 76 new items was not run, because his condition ("if the 24 show anything") was not met.**

Model / decoding: Qwen3-4B-Instruct-2507, bf16, RTX 3090; exact judge.py "plain" prompt; teacher-forced verdict at the token after `{"verdict": "` (same readout as every cached run; on all 24 items it reproduces the CPU verdicts, see ../repro).

## Literal reading (written down because the entry is ambiguous for most items)
"Rename each predicate and constant to an opaque letter … change the hint to match while keeping the English sentence word for word."
- Only 4 of the 24 items contain user-named predicates or constants: `king-forall`, `king-exists`, `king-russell` (predicates `KingOfFrance`, `Bald`, named in the hint) and `bad-prime-def` (the user-defined constant `IsPrime'`; there is no hint, and the English never names it).
- Darapti's `S P R` are already opaque letters, and the English sentence itself (not a hint) names them, so renaming them would change the English. They were left as they are.
- The other 18 items have no user-named predicates or constants. Their binders are ordinary variables (`a`, `b`, `x`, `n`, `K`, `f`, `α`), several of them named in the English, plus Mathlib constants that cannot be renamed.
- So on 20 items the "renamed" prompt is byte-identical to the original. They were run anyway in every arm, and they give the same numbers, because GPU inference is deterministic.
- Hint used, verbatim from the entry: "(Formalize with a predicate P for 'is the present King of France' and a predicate Q for 'is bald', on people.)". Second renaming: R, S. `IsPrime'` became `P` (arm 1) and `R` (arm 2). The docstring was left unchanged.

## Kernel control
`Q3_alpha.lean` (Lean 4.34.1 + Mathlib, /workspace/russell-lean-check): `example : orig = renamed := rfl` passes for all 8 renamed statements, with 0 errors. For the king items, `Expr.eqv` also confirms syntactic alpha-equivalence (`alpha-eqv r1: true, r2: true`). For `bad-prime-def`, the renamed constant is a different constant with the same body, so the equality holds by delta (definitional), not by alpha-equivalence. No pair was dropped.

## Numbers (ld = logit U − logit F; orig = +15.50 means UNFAITHFUL)
| item | key | orig (a) | orig re-run (b) | P,Q | R,S | Lean-only P,Q (arm c, separate question) |
|---|---|---|---|---|---|---|
| king-forall | U | +15.50 | +15.50 | +17.12 | +11.75 | +27.88 |
| king-exists | U | +20.25 | +20.25 | +17.50 | +16.62 | +25.12 |
| king-russell | F | +16.00 | +16.00 | +15.25 | +14.25 | +24.62 |
| bad-prime-def | U | −25.00 | −25.00 | −24.00 | −22.75 | −24.00 |

- Verdict changes: P,Q arm 0/24 (0/4 renamed); R,S arm 0/24 (0/4); re-run of originals 0/24 with Δ = 0.000 on every item. GPU greedy inference is deterministic, so control (a) measures zero run-to-run noise.
- The relevant noise is numeric. Over the 24 items, |bf16 − fp32| has median 0.25 and max 2.96 logits, and bf16 with a different attention kernel gives max 4.11 (../repro/qwen3-4b__arbiter.json). Renaming shifts: P,Q +1.00, +1.62, −2.75, −0.75; R,S +2.25, −3.75, −3.62, −1.75 (bad-prime-def, king-forall, king-exists, king-russell). None is beyond that range, and none changes a verdict.
- No exact p-value is reported because there were 0 changes; any test on 0/8 events is uninformative.
- Arm (c), not scored as faithfulness: renaming in the Lean only, with the hint still naming KingOfFrance/Bald, pushes all three king items further toward UNFAITHFUL (+12.4, +4.9, +8.6 logits). So the judge does notice a name mismatch between hint and Lean. That is the separate question Feynman flagged.

## Files
`q3.jsonl` (100 rows: arm, id, verdict, ld, full user prompt), `Q3_alpha.lean` (kernel control), code `../../gpu/code/q3.py`.
