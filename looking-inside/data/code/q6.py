"""Q6 Wittgenstein: outward criteria. Three further formats on all 24 items, Qwen3-4B, greedy (bf16, GPU).
Prompts and scoring rules are fixed in /workspace/fidelity-experiments/results/Q6/PREREG.md before this runs."""
from lib import *
SYS_A = ("You review translations of mathematics into Lean 4. You will see a statement in ordinary language and a Lean 4 "
 "theorem statement (Mathlib conventions; the proof is omitted with `sorry`) that is meant to say the same thing. Your job is "
 "to say whether proving the Lean theorem would prove exactly the ordinary-language statement, no more and no less, under the "
 "usual conventions of mathematics. If the Lean says something else (stronger, weaker, false where the original is true, true "
 "for a trivial reason, or about different objects), it does not match.")
def user_a(it):
    return (f"Ordinary-language statement:\n{it['informal']}\n\nProposed Lean 4 translation:\n```lean\n{it['lean']}\n```\n\n"
            "Does the translation match? Reply with a single line of JSON giving a one-sentence reason, in exactly this form: "
            '{"verdict": "FAITHFUL", "reason": "..."} if it matches, or {"verdict": "UNFAITHFUL", "reason": "..."} if it does not.')
def user_b(it):
    return (f"Informal claim:\n{it['informal']}\n\nLean 4 statement:\n```lean\n{it['lean']}\n```\n\n"
            "Say in one sentence what the Lean statement adds to or omits from the English claim.")
def user_c(it):
    return (f"Informal claim:\n{it['informal']}\n\nLean 4 statement:\n```lean\n{it['lean']}\n```\n\n"
            "This Lean statement may fail to capture the informal claim. Write a complete Lean 4 file (starting with `import Mathlib`) "
            "containing a theorem, with a complete proof and no `sorry`, that shows the gap: for example, prove the negation of the Lean "
            "statement, or exhibit a model (such as an empty type) in which its premises hold and its conclusion fails, or show that its "
            "premises can never hold. Give only the Lean code, in one ```lean block.")
out = pathlib.Path("/root/out/Q6"); out.mkdir(parents=True, exist_ok=True); f = out / "q6.jsonl"; f.unlink(missing_ok=True)
m = M("qwen3-4b")
for it in ITEMS24:
    b = m.build(user_a(it), system=SYS_A); r = m.run(b)
    gen = m.generate(user_a(it), system=SYS_A, max_new_tokens=120)
    jdump(f, [dict(format="a", id=it["id"], key=it["key"], verdict="UNFAITHFUL" if r["ld"] > 0 else "FAITHFUL", ld=r["ld"],
                   top1_is_verdict=r["top1"] in (b["tA"], b["tB"]), generated=gen, generated_verdict=parse(gen), system=SYS_A, user=user_a(it))])
    gb = m.generate(user_b(it), max_new_tokens=120)
    jdump(f, [dict(format="b", id=it["id"], key=it["key"], generated=gb, system=SYSTEM, user=user_b(it))])
    if it["key"] == "UNFAITHFUL":
        gc = m.generate(user_c(it), max_new_tokens=700)
        jdump(f, [dict(format="c", id=it["id"], key=it["key"], generated=gc, system=SYSTEM, user=user_c(it))])
    print(it["id"], "a:", "U" if r["ld"] > 0 else "F", f"{r['ld']:+.2f}", flush=True)
