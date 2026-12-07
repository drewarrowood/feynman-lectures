# Attribution (gradient x input of logit(UNFAITHFUL) - logit(FAITHFUL) at the verdict position)

## qwen3-4b

| pair | verdict (unf / faith twin) | diff tokens | enrichment in UNFAITHFUL twin | enrichment in FAITHFUL twin | signed attr. on diff tokens (unf / faith) |
|---|---|---|---|---|---|
| darapti-noimport vs darapti-import | FAITHFUL / FAITHFUL | `` / `) (hS : �� x, S x` | – | 2.01 | – / +0.6 |
| quant-swap vs quant-ok | UNFAITHFUL / FAITHFUL | `: ℕ, ∀ n` / `∀ n : ℕ,` | 1.28 | 0.18 | -0.1 / -0.0 |
| real-div-zero vs real-div-ok | UNFAITHFUL / FAITHFUL | `` / `≠ 0 → x` | – | 1.23 | – / -1.0 |
| gauss-offbyone vs gauss-ok | FAITHFUL / FAITHFUL | `n,` / `(n + 1),` | 0.95 | 0.74 | -0.2 / +4.5 |
| evt-no-order vs evt-ok | FAITHFUL / FAITHFUL | `` / `) (hab : a ≤ b` | – | 0.48 | – / -0.0 |
| bdd-no-compact vs bdd-ok | FAITHFUL / FAITHFUL | `` / `) (hK : IsCompact K` | – | 0.57 | – / -0.6 |
| inj-no-finite vs inj-ok | FAITHFUL / FAITHFUL | `` / `[Finite α]` | – | 2.25 | – / -0.2 |
| king-forall vs king-russell | UNFAITHFUL / UNFAITHFUL | `∀` / `�� ∧ (�� y, KingOfFrance y y =` | 3.05 | 0.82 | +0.4 / +1.2 |
| king-exists vs king-russell | UNFAITHFUL / UNFAITHFUL | `` / `(�� y, KingOfFrance y → y = x)` | – | 0.80 | – / +1.3 |

Enrichment = (share of |attribution| inside the Lean block that falls on the differing tokens) / (share of tokens that are differing). 1.0 = no extra weight.
Median enrichment: unfaithful twin 1.28, faithful twin 0.80; unfaithful > faithful in 3/3 pairs (one-sided sign test p=0.125).
