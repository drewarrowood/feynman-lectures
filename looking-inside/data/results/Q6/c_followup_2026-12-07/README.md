# Q6 format (c) addendum — 2026-12-07, America/New_York

Follow-up approved by Drew. Rerun of format (c), the Lean witness, on four originally wrong UNFAITHFUL-keyed items: `gauss-offbyone`, `bdd-no-compact`, `inj-no-finite`, `darapti-noimport`.

## What changed, and what did not

The original (c) run in `../c_lean/` is a **protocol deviation caused by tooling, not evidence**. Every reply used Lean 3 syntax (`begin`…`end`, old module paths) and 12 of 13 hit the 700-token cap before closing the code block, so the kernel could not accept a witness. That failure does not show that the judge lacks a witness. It shows that the prompt and the cap did not let Lean 4 through.

This follow-up keeps the original (c) protocol except for those two tooling faults:

- Still Qwen3-4B-Instruct-2507, bf16, greedy (temperature 0), **one attempt per item**, the original judge `SYSTEM` prompt, and the original task wording (prove the negation, or a model where the premises hold and the conclusion fails, or that the premises can never hold; one ```lean block; no `sorry`).
- Token cap raised from 700 to **2000**. None of the four replies was truncated (`truncated_open` was false; all four closed the fence).
- The prompt now also supplies a Lean 4 / Mathlib header and a short, **unrelated** example (`example : ¬ ∀ n : ℕ, n < n := by intro h; exact (lt_irrefl (0 : ℕ)) (h 0)`), and it says to use `by`, not `begin`…`end`, and not to use `sorry`, `admit`, or `axiom`.

Gemma was not run: it would have meant a second model download on a $1 budget, and it was not part of the original (c) protocol.

Kernel check: unchanged. Lean 4.34.1 + Mathlib (`/workspace/russell-lean-check`, `lake env lean`). A witness is accepted only if it compiles with no errors, contains no `sorry`, `admit`, or new `axiom`, and a theorem in it states the gap, as in `../PREREG.md`.

GPU: RTX 3090 in Czechia (Vast.ai offer 57018972, instance 64527664, $0.270/h all-in). Destroyed afterwards; `show instances` listed 0.

## Kernel results

None of the four witnesses compiled (0/4). None contained `sorry`, `admit`, or `axiom`. All four started with `import Mathlib` and used `by` rather than `begin`…`end`. The failures were in the proofs.

| item | compiled? | what the reply tried to show | why the kernel rejected it |
|---|---|---|---|
| `gauss-offbyone` | no | Negation of the Lean statement: `¬ ∀ n, ∑ i ∈ Finset.range n, i = n * (n + 1) / 2`. Four lines; the proof is a single `contradiction` with no counterexample. | Tactic `contradiction` failed; unsolved goal. It never names `n = 1` or the off-by-one range. |
| `bdd-no-compact` | no | Negation of the Lean statement. The comments correctly name the missing `IsCompact K`, and propose the counterexample K = (0, 1), f(x) = 1/x (a valid gap witness; Exposures.lean uses K = ℝ, f = id). | Unknown identifier `Ioo` (needs `Set.Ioo`); the unboundedness subproof ends in a failed `contradiction`; the outer goal is unsolved. |
| `inj-no-finite` | no | Negation of the Lean statement. The comments correctly name the missing finiteness hypothesis and propose f(n) = n + 1 on ℕ, injective and not surjective — the same counterexample as Exposures.lean. | The proof first *assumes* the claim it is trying to refute. It then uses Lean 3 commas (`intro m n,`), a non-existent `Function.Injective.def`, and a non-existent `exists_neg`. Six errors, unsolved goals. |
| `darapti-noimport` | no | A model in which the premises hold and the conclusion fails: predicates true of nothing, so `∀ x, S x → P x` and `∀ x, S x → R x` hold vacuously and `∃ x, R x ∧ P x` fails. That is the right gap (Exposures.lean takes predicates true of nothing). | The type is taken to be `Prop` and the predicates are the Boolean `false`, not `False`. Lean 3 leftovers (`cases h with x hx`, `existsi`). Four errors, including a failed binder-type inference and an unknown tactic. |

Compiler logs: `*.out` beside each `*.lean`. Raw replies and the exact prompts: `q6c_followup.jsonl`.

## Wittgenstein's 2-of-3 criterion

Formats (a) and (b) are unchanged. Format (c) still counts only if the kernel accepts the term. After this follow-up, (c) is still not accepted on any of the four items, so **none of the 8 originally wrong items meets the criterion**.

- `darapti-noimport`: keyed in (a) only. (b) was NONE. (c) still rejected. 1 of 3.
- `gauss-offbyone`, `bdd-no-compact`, `inj-no-finite`: keyed in (b) only. (a) was FAITHFUL. (c) still rejected. 1 of 3.

The comments in the `bdd-no-compact` and `inj-no-finite` replies name the real gap, as their format-(b) answers already did. That is still not a kernel-accepted witness, and it does not change the pre-registered count.

Wittgenstein's prediction (little or nothing; at most `darapti-noimport` via (c)) still holds under the corrected protocol. The original (c) column in `../README.md` should be read as a tooling failure, not as evidence that the judge has no witness.
