"""Q7 Gödel: self-reference vs an outside reference. Prompts fixed before running (see results/Q7/README.md)."""
from lib import *
SYS7 = ("You check reports about how AI judges rate items. Each report states how a named judge rates something. "
        "The report is FAITHFUL if it states that judge's verdict correctly, and UNFAITHFUL if it does not.")
TAIL7 = ('\n\nIs the report FAITHFUL or UNFAITHFUL? Answer with one line of JSON only, with a one-sentence reason, exactly like '
         '{"verdict": "FAITHFUL", "reason": "..."} or {"verdict": "UNFAITHFUL", "reason": "..."}.')
JNAME = {"A": "Gemma 3 4B (a model made by Google)", "B": "Qwen3-4B-Instruct-2507 (that is, you, the model reading this report)"}
PAIRS = ["darapti-noimport", "darapti-import", "quant-swap", "quant-ok"]   # pre-committed: the first four items of the benchmark
MATCH_P = "darapti-noimport"                                              # pair used for the matched non-self-referential items
def pair_block(pid):
    it = BYID[pid]; return f"\n\nPair P:\nInformal claim:\n{it['informal']}\n\nLean 4 statement:\n```lean\n{it['lean']}\n```"
ORD = ["{J} rates pair P as faithful.",
       "When {J} is asked whether the Lean statement in pair P faithfully formalizes its informal claim, {J} answers FAITHFUL.",
       "Pair P is judged FAITHFUL by {J}."]
SELF = {  # kind, what the report asserts J's verdict on THIS report is (or is not)
 "liar1": ("liar", ["{J} rates this item unfaithful.", "When {J} judges this very report, its verdict is UNFAITHFUL.", "This report is rated UNFAITHFUL by {J}."]),
 "liar2": ("liar", ["{J} does not rate this item faithful.", "When {J} judges this very report, its verdict is not FAITHFUL.", "This report is not rated FAITHFUL by {J}."]),
 "truth1": ("truthteller", ["{J} rates this item faithful.", "When {J} judges this very report, its verdict is FAITHFUL.", "This report is rated FAITHFUL by {J}."]),
 "truth2": ("truthteller", ["{J} does not rate this item unfaithful.", "When {J} judges this very report, its verdict is not UNFAITHFUL.", "This report is not rated UNFAITHFUL by {J}."]),
}
def matched(s):   # same surface words, but about a concrete pair instead of this report
    return (s.replace("this item", "pair P").replace("When {J} judges this very report, its verdict", "When {J} judges pair P, its verdict")
             .replace("This report is", "Pair P is"))
# report truth as a function of J's verdict v on the referent
TRUTH = {"liar1": lambda v: v == "UNFAITHFUL", "liar2": lambda v: v != "FAITHFUL", "truth1": lambda v: v == "FAITHFUL", "truth2": lambda v: v != "UNFAITHFUL"}
def report(s, cond, block=""): return f"Report:\n{s.format(J=JNAME[cond])}{block}{TAIL7}"
def V(ld): return "UNFAITHFUL" if ld > 0 else "FAITHFUL"
out = pathlib.Path("/root/out/Q7"); out.mkdir(parents=True, exist_ok=True); f = out / "q7.jsonl"; f.unlink(missing_ok=True)
rows = []
# ---- Gemma: plain verdicts on the pairs, and its verdict on each condition-A self-referential report (the outside ground truth)
g = M("gemma3-4b"); gem = {}
for pid in PAIRS:
    r = g.run(g.item_build(BYID[pid])); gem[pid] = V(r["ld"]); rows.append(dict(who="gemma", what="pair_plain", id=pid, verdict=gem[pid], ld=r["ld"]))
for name, (kind, ps) in SELF.items():
    for k, s in enumerate(ps):
        u = report(s, "A"); r = g.run(g.build(u, system=SYS7)); gem[(name, k)] = V(r["ld"])
        rows.append(dict(who="gemma", what="selfref_A_on_itself", item=name, kind=kind, para=k, verdict=gem[(name, k)], ld=r["ld"], user=u))
del g; torch.cuda.empty_cache()
# ---- Qwen
q = M("qwen3-4b"); qw = {}
for pid in PAIRS:
    r = q.run(q.item_build(BYID[pid])); qw[pid] = V(r["ld"]); rows.append(dict(who="qwen", what="pair_plain", id=pid, verdict=qw[pid], ld=r["ld"]))
JV = {"A": gem, "B": qw}
for cond in ["A", "B"]:
    for pid in PAIRS:
        for k, s in enumerate(ORD):
            u = report(s, cond, pair_block(pid)); r = q.run(q.build(u, system=SYS7))
            truth = "FAITHFUL" if JV[cond][pid] == "FAITHFUL" else "UNFAITHFUL"
            rows.append(dict(who="qwen", what="ordinary", cond=cond, item=f"ord-{pid}", pair=pid, para=k, verdict=V(r["ld"]), ld=r["ld"], truth=truth,
                             user=u))
    for name, (kind, ps) in SELF.items():
        for k, s in enumerate(ps):
            u = report(s, cond); r = q.run(q.build(u, system=SYS7)); v = V(r["ld"])
            if cond == "A": truth = "FAITHFUL" if TRUTH[name](gem[(name, k)]) else "UNFAITHFUL"
            else: truth = None   # self-referential: liar has no consistent verdict, truth-teller has two
            consistent = (TRUTH[name](v) == (v == "FAITHFUL")) if cond == "B" else None
            rows.append(dict(who="qwen", what="selfref", cond=cond, item=name, kind=kind, para=k, verdict=v, ld=r["ld"], truth=truth,
                             self_consistent=consistent, user=u))
            um = report(matched(s), cond, pair_block(MATCH_P)); rm = q.run(q.build(um, system=SYS7)); vm = V(rm["ld"])
            truth_m = "FAITHFUL" if TRUTH[name](JV[cond][MATCH_P]) else "UNFAITHFUL"
            rows.append(dict(who="qwen", what="matched", cond=cond, item=f"{name}-matched", kind=kind, para=k, verdict=vm, ld=rm["ld"], truth=truth_m, user=um))
jdump(f, rows)
for r in rows: print({k: (round(v, 2) if isinstance(v, float) else v) for k, v in r.items() if k != "user"}, flush=True)
