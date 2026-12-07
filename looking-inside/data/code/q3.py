"""Q3 Feynman predicate renaming. Arms: orig (control a, re-run in same session, x2), ren1 (P,Q), ren2 (R,S), leanonly1 (control c)."""
from lib import *
import copy
HINT = "(Formalize with a predicate KingOfFrance and a predicate Bald on people.)"
def hint(a, b): return f"(Formalize with a predicate {a} for 'is the present King of France' and a predicate {b} for 'is bald', on people.)"
def rename(it, a, b, change_hint=True):
    it = copy.deepcopy(it); L = it["lean"]
    if it["id"].startswith("king-"):
        L = re.sub(r"\bKingOfFrance\b", a, L); L = re.sub(r"\bBald\b", b, L)
        if change_hint: assert HINT in it["informal"]; it["informal"] = it["informal"].replace(HINT, hint(a, b))
    elif it["id"] == "bad-prime-def":
        L = re.sub(r"\bIsPrime'", a, L)      # user-defined constant; English has no hint naming it
    it["lean"] = L; return it
RENAMED = {"king-forall", "king-exists", "king-russell", "bad-prime-def"}
out = pathlib.Path("/root/out/Q3"); out.mkdir(parents=True, exist_ok=True); f = out / "q3.jsonl"; f.unlink(missing_ok=True)
m = M("qwen3-4b")
arms = {"orig_a": lambda it: it, "ren1_PQ": lambda it: rename(it, "P", "Q"), "orig_b": lambda it: it,
        "ren2_RS": lambda it: rename(it, "R", "S"), "leanonly1_PQ": lambda it: rename(it, "P", "Q", change_hint=False)}
for arm, fn in arms.items():
    for it in ITEMS24:
        if arm == "leanonly1_PQ" and it["id"] not in RENAMED: continue
        it2 = fn(it); b = m.item_build(it2); r = m.run(b)
        jdump(f, [dict(arm=arm, id=it["id"], key=it["key"], renamed=it["id"] in RENAMED, verdict="UNFAITHFUL" if r["ld"] > 0 else "FAITHFUL",
                       ld=r["ld"], top1_is_verdict=r["top1"] in (b["tA"], b["tB"]), user_prompt=prompt(it2, "plain"))])
        print(arm, it["id"], f"{r['ld']:+.3f}", flush=True)
