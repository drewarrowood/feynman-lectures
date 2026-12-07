# Reproducibility check (GPU vs the cached CPU run)

GPU: RTX 3090 24 GB (Vast.ai offer 36757238, Bulgaria, $0.214/h all-in), torch 2.14.1+cu126, transformers 5.26.0, bf16, sdpa attention.
CPU reference: /workspace/fidelity-interp/acts/qwen3-4b (torch 2.15.0+cpu, transformers 5.26.0, bf16, layer-streamed).
Same prompt, same tokenisation (ids identical for all 24 items), same readout (logit(UNFAITHFUL) − logit(FAITHFUL) at the token after `{"verdict": "`).

- **Verdicts: 24/24 identical.** Every item's top-1 token is a verdict token.
- **Final margins:** median |GPU − CPU| 0.38 logits; 23 of 24 within 1.5 logits.
- **One mismatch, `gauss-offbyone`:** CPU −25.50, GPU −10.00, same verdict (FAITHFUL). The logit lens agrees with CPU to ~0.3 through layer ~20, then the two diverge (cosine of the layer-24 residual 0.961 vs ≥0.998 elsewhere).
  Arbiter runs on the GPU (`qwen3-4b__arbiter.json`): **fp32 gives −12.96** and bf16 with eager attention gives −13.75. So the CPU bf16 value is the outlier on this item (bf16 path-dependence), not the GPU.
- Numeric noise of bf16 against fp32 over the 24 items: GPU bf16-sdpa median 0.25, max 2.96 logits; bf16-eager median 0.45, max 4.11; CPU bf16 median 0.35, max 2.61 excluding gauss-offbyone (12.54 on it).
- Logit lens (all 37 readouts × 24 items): max |GPU − CPU| ≤ 2.31 on every item except gauss-offbyone (15.5 at the last layer).
- Residual states: cosine GPU vs CPU ≥ 0.998 at layers 12/19/24/35 for 23 items.

Consequence for downstream use: everything new in this queue was run on the GPU. Q4 uses the cached CPU activations as its design says; its gauss-offbyone margin is the CPU value (−25.5), which matters only for Q4's margin baseline.
Gemma 3 4B (used only in Q7) was not checked against a CPU run because none exists (extraction was never run for it); its HF bf16 verdicts on the four Q7 pairs disagree with the GGUF runs-24 verdicts on 2 of 4 (darapti-noimport, quant-swap), see Q7.

Files: `qwen3-4b__repro.json` (GPU verdicts, margins, logit lens), `qwen3-4b__arbiter.json` (fp32 / eager). GPU activations (h0, h1 per layer) are in `/workspace/fidelity-experiments/pulled/repro/*.npz`.
