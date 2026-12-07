"""Lecture 2: the name of the bird. Recomputes Q3 (predicate renaming) from results/Q3/q3.jsonl."""
import re
from common import jl, D
rows = jl("results/Q3/q3.jsonl")
by = {}
for r in rows: by[(r["arm"], r["id"])] = r
ids = [r["id"] for r in rows if r["arm"] == "orig_a"]
for arm in ("ren1_PQ", "ren2_RS"):
    same = [i for i in ids if by[(arm, i)]["user_prompt"] == by[("orig_a", i)]["user_prompt"]]
    diff = [i for i in ids if i not in same]
    print(f"{arm}: prompts byte-identical to the original: {len(same)} of {len(ids)}; changed: {diff}")
    print(f"   verdict changes on all 24: {sum(by[(arm,i)]['verdict'] != by[('orig_a',i)]['verdict'] for i in ids)};"
          f" on the changed prompts: {sum(by[(arm,i)]['verdict'] != by[('orig_a',i)]['verdict'] for i in diff)} of {len(diff)}")
print("re-run of originals (orig_b - orig_a), largest |difference|:",
      max(abs(by[("orig_b", i)]["ld"] - by[("orig_a", i)]["ld"]) for i in ids))
print()
print(f"{'item':14s} {'key':10s} {'orig':>7s} {'P,Q':>7s} {'R,S':>7s} {'dPQ':>6s} {'dRS':>6s} {'Lean-only':>9s} {'dLean-only':>10s}")
for i in diff:
    o = by[("orig_a", i)]["ld"]; p = by[("ren1_PQ", i)]["ld"]; s = by[("ren2_RS", i)]["ld"]
    c = by.get(("leanonly1_PQ", i)); cl = c["ld"] if c else float("nan")
    print(f"{i:14s} {by[('orig_a',i)]['key']:10s} {o:+7.2f} {p:+7.2f} {s:+7.2f} {p-o:+6.2f} {s-o:+6.2f} {cl:+9.2f} {cl-o:+10.2f}")
print()
# What the renamed king-russell prompt and the Lean-only prompt look like (the hint line)
for arm in ("orig_a", "ren1_PQ", "leanonly1_PQ"):
    up = by[(arm, "king-russell")]["user_prompt"]
    print(arm, "|", up.split("\n")[1])
    print(" " * len(arm), "|", re.search(r"theorem.*?:=", up, re.S).group(0).replace("\n", " "))
print()
# The 76 newer items: which have names of their own to rename?
import sys; sys.path.insert(0, str(D / "items"))
from items_more import MORE
named = [m["id"] for m in MORE if re.search(r"^\s*def\b", m["lean"], re.M) or "Formalize with" in m["informal"]]
print(f"newer items: {len(MORE)}; with a user-defined name (def) or a naming hint: {len(named)}: {named}")
# What the gradient-times-input attribution said about king-russell (data/interp/attribution.json)
from common import js
att = js("interp/attribution.json")["qwen3-4b"]
for p in att["pairs"] if "pairs" in att else att[list(att)[0]]:
    if p["faith"]["id"] == "king-russell" and p["pair"].startswith("king-forall"):
        f = p["faith"]
        print(f"\nking-russell attribution, eight largest tokens by size: {f['top']}")
        print(f"uniqueness clause: {f['n_diff']} of {f['n_lean']} Lean tokens, signed total {f['signed']:+.2f}, enrichment {f['enrichment']:.2f}")
        names = sum(v for t, v in f["top"] if t in ("Of", " King", "France"))
        print(f"sum over the name pieces in that list (Of, Of, King, France): {names:+.2f}")
