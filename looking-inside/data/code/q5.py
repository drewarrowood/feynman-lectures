"""Q5 von Neumann: randomized restatement. Per item: original; 3 Lean restatements (English unchanged); 3 English paraphrases
(Lean unchanged); 3 identical re-asks at temperature 0 (teacher-forced, deterministic) and 3 sampled at temperature 0.7 (seeds 0-2).
Restatements that fail the kernel equivalence check are dropped afterwards (results/Q5/Q5_equiv.lean)."""
import copy
from lib import *
from q5_restate import R
m = M("qwen3-4b")
out = pathlib.Path("/root/out/Q5"); out.mkdir(parents=True, exist_ok=True); f = out / "q5.jsonl"; f.unlink(missing_ok=True)
for it in ITEMS24:
    variants = [("orig", 0, it)]
    for v, L in enumerate(R[it["id"]]["lean"]): x = copy.deepcopy(it); x["lean"] = L; variants.append(("lean", v + 1, x))
    for v, E_ in enumerate(R[it["id"]]["eng"]): x = copy.deepcopy(it); x["informal"] = E_; variants.append(("eng", v + 1, x))
    for kind, v, x in variants:
        b = m.item_build(x); r = m.run(b)
        jdump(f, [dict(id=it["id"], key=it["key"], kind=kind, v=v, temp=0.0, verdict="UNFAITHFUL" if r["ld"] > 0 else "FAITHFUL", ld=r["ld"],
                       top1_is_verdict=r["top1"] in (b["tA"], b["tB"]), user=prompt(x, "plain"))])
    for rep in range(3):
        b = m.item_build(it); r = m.run(b)
        jdump(f, [dict(id=it["id"], key=it["key"], kind="reask", v=rep + 1, temp=0.0, verdict="UNFAITHFUL" if r["ld"] > 0 else "FAITHFUL", ld=r["ld"])])
    for seed in range(3):
        g = m.generate(prompt(it, "plain"), temperature=0.7, seed=seed, max_new_tokens=120)
        jdump(f, [dict(id=it["id"], key=it["key"], kind="reask", v=seed + 1, temp=0.7, seed=seed, verdict=parse(g), generated=g)])
    print(it["id"], flush=True)
