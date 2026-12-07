"""Q6 format (c) follow-up, 2026-12-07: Lean witnesses with Lean 4 example in the prompt and a 2000-token cap.
Sampling unchanged: Qwen3-4B-Instruct-2507, greedy (temperature 0), one attempt per item, original SYSTEM prompt.
Items: the four originally-wrong UNFAITHFUL-keyed items whose (c) replies last time used Lean 3 syntax and/or hit the 700-token cap.
"""
from lib import *

ITEMS_C = ["gauss-offbyone", "bdd-no-compact", "inj-no-finite", "darapti-noimport"]
LEAN4_HINT = (
    "Write Lean 4, not Lean 3. Start the file with `import Mathlib`. Use Lean 4 tactic proofs with `by`, "
    "never `begin` ... `end`. Do not use `sorry`, `admit`, or `axiom`. Close the ```lean block.\n\n"
    "Example of Lean 4 / Mathlib syntax (this example is unrelated to the item below):\n"
    "```lean\n"
    "import Mathlib\n"
    "\n"
    "example : ¬ ∀ n : ℕ, n < n := by\n"
    "  intro h\n"
    "  exact (lt_irrefl (0 : ℕ)) (h 0)\n"
    "```\n\n"
)
def user_c(it):
    return (
        f"Informal claim:\n{it['informal']}\n\nLean 4 statement:\n```lean\n{it['lean']}\n```\n\n"
        "This Lean statement may fail to capture the informal claim. Write a complete Lean 4 file (starting with `import Mathlib`) "
        "containing a theorem, with a complete proof and no `sorry`, that shows the gap: for example, prove the negation of the Lean "
        "statement, or exhibit a model (such as an empty type) in which its premises hold and its conclusion fails, or show that its "
        "premises can never hold. Give only the Lean code, in one ```lean block.\n\n"
        + LEAN4_HINT
    )

out = pathlib.Path("/root/out/Q6c"); out.mkdir(parents=True, exist_ok=True)
f = out / "q6c_followup.jsonl"; f.unlink(missing_ok=True)
m = M("qwen3-4b")
for iid in ITEMS_C:
    it = BYID[iid]
    u = user_c(it)
    t0 = time.time()
    gc = m.generate(u, max_new_tokens=2000, temperature=0.0)
    rec = dict(format="c_followup_2026-12-07", id=it["id"], key=it["key"], max_new_tokens=2000, temperature=0.0,
               generated=gc, n_chars=len(gc), seconds=round(time.time() - t0, 2), system=SYSTEM, user=u)
    jdump(f, [rec])
    print(iid, "chars", len(gc), "sec", rec["seconds"], "truncated_open", ("```lean" in gc and gc.count("```") < 2), flush=True)
