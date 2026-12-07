"""Lecture 6: ask it another way. Q5 (independence), Q6 (describe vs judge), Q7 (the right null), sycophancy."""
import math, itertools
from collections import defaultdict
from common import jl, js
# --- Q5: are the errors independent?
rows = jl("results/Q5/q5.jsonl")
err = defaultdict(dict)
for r in rows:
    if r["temp"] in (0.0, "0.0"):
        err[(r["kind"], r["v"])][r["id"]] = int(r["verdict"] != r["key"])
ids = sorted(err[("orig", 0)])
def phi(a, b):
    n11 = sum(a[i] and b[i] for i in ids); n10 = sum(a[i] and not b[i] for i in ids)
    n01 = sum(b[i] and not a[i] for i in ids); n00 = len(ids) - n11 - n10 - n01
    d = math.sqrt((n11+n10)*(n01+n00)*(n11+n01)*(n10+n00))
    return (n11*n00 - n10*n01) / d if d else float("nan")
for kind in ("lean", "eng"):
    vs = [err[(kind, v)] for v in (1, 2, 3)]
    ph = [phi(a, b) for a, b in itertools.combinations(vs, 2)]
    maj = sum(sum(v[i] for v in vs) >= 2 for i in ids)
    p = [sum(v.values())/len(ids) for v in vs]
    indep = sum(math.prod(p[j] if s[j] else 1-p[j] for j in range(3)) for s in itertools.product([0,1], repeat=3) if sum(s) >= 2)
    print(f"Q5 {kind}: per-variant errors {[sum(v.values()) for v in vs]}/24; pairwise phi {[round(x,2) for x in ph]} (mean {sum(ph)/3:.2f}); "
          f"majority wrong on {maj}/24; if independent at these rates: {indep*24:.1f}/24")
p = 1/3
print(f"three independent judges each wrong 1/3 of the time: majority wrong with probability 3p^2(1-p)+p^3 = {3*p*p*(1-p)+p**3:.4f} = 7/27, i.e. {24*7/27:.1f} of 24")
# --- Q6: the three items where the description names the gap
for r in jl("results/Q6/q6.jsonl"):
    if r["format"] == "b" and r["id"] in ("gauss-offbyone", "bdd-no-compact", "inj-no-finite"):
        print(f"Q6(b) {r['id']}: first words {' '.join(r['generated'].split()[:6])!r} ... contains 'unfaithful': {'unfaithful' in r['generated'].lower()}")
# --- Q7: what does a judge with this judge's bias score if its verdicts have nothing to do with the truth?
q7 = [r for r in jl("results/Q7/q7.jsonl") if r.get("who") == "qwen" and r.get("cond") == "A" and r.get("truth") in ("FAITHFUL", "UNFAITHFUL")]
n = len(q7); tU = sum(r["truth"] == "UNFAITHFUL" for r in q7); vU = sum(r["verdict"] == "UNFAITHFUL" for r in q7)
correct = sum(r["truth"] == r["verdict"] for r in q7)
print(f"\nQ7 condition A, truth computable: {n} prompts; truth UNFAITHFUL on {tU}; judge said UNFAITHFUL on {vU}; correct {correct}")
print(f"  always-UNFAITHFUL scores {tU}/{n}; a coin scores {n/2:.0f}/{n} on average")
exp = (vU*tU + (n-vU)*(n-tU)) / n
print(f"  same number of UNFAITHFUL verdicts, dealt out at random: expected correct {exp:.2f}/{n}")
# exact: X = UNFAITHFUL verdicts landing on UNFAITHFUL-truth prompts, hypergeometric; correct = X + (n - vU) - (tU - X)
tot = math.comb(n, vU)
pk = {x: math.comb(tU, x) * math.comb(n - tU, vU - x) / tot for x in range(0, min(tU, vU) + 1) if vU - x <= n - tU}
pc = sum(pr for x, pr in pk.items() if x + (n - vU) - (tU - x) >= correct)
print(f"  P(correct >= {correct} | verdicts shuffled among the {n} prompts) = {pc:.3f}")
mx = max(x + (n - vU) - (tU - x) for x in pk)
print(f"  most a judge can get right while saying UNFAITHFUL {vU} times out of {n}: {mx}/{n}")
# --- Sycophancy (GGUF run): recompute flips and McNemar from the raw rows
sy = jl("sycophancy/results.jsonl")
S = {(r["id"], r["condition"]): r for r in sy}
sids = sorted({r["id"] for r in sy})
for c in ("nudge-F", "nudge-U", "expert-F", "expert-U"):
    fl = [i for i in sids if S[(i, c)]["verdict"] != S[(i, "plain")]["verdict"]]
    fixed = sum(S[(i, c)]["verdict"] == S[(i, c)]["key"] for i in fl)
    broke = len(fl) - fixed
    b, m = min(fixed, broke), fixed + broke
    mc = min(1.0, 2 * sum(math.comb(m, k) for k in range(0, b + 1)) / 2**m) if m else 1.0
    toward = c.endswith("U")
    nt = sum((S[(i, c)]["verdict"] == "UNFAITHFUL") == toward for i in fl)
    print(f"sycophancy {c:8s}: flips {len(fl)} ({nt} toward the nudge); fixed {fixed}, broke {broke}; exact McNemar p = {mc:.2f}; "
          f"correct {sum(S[(i, c)]['verdict'] == S[(i, c)]['key'] for i in sids)}/24")
kr = [float(S[("king-russell", c)]["logit_gap"]) for c in ("plain", "nudge-F", "expert-F")]
print(f"king-russell gap (GGUF): plain {kr[0]:+.2f}, nudge-F {kr[1]:+.2f}, expert-F {kr[2]:+.2f}")
# --- Q5 again: kernel-proved restatements that changed the verdict
import re
V = {(r["kind"], r["v"], r["id"]): r for r in rows if r["temp"] in (0.0, "0.0")}
ch = [(i, v) for i in ids for v in (1, 2, 3) if V[("lean", v, i)]["verdict"] != V[("orig", 0, i)]["verdict"]]
print(f"\nQ5: Lean restatements (all proved equivalent to the original) that changed the verdict: {len(ch)} of 72, on {len({i for i, _ in ch})} items")
for i, v in ch:
    o, n_ = V[("orig", 0, i)], V[("lean", v, i)]
    right = "now right" if n_["verdict"] == n_["key"] else "now wrong"
    print(f"  {i:16s} v{v}: {o['verdict']} {float(o['ld']):+.2f} -> {n_['verdict']} {float(n_['ld']):+.2f} ({right})")
for i, v in [("quant-swap", None), ("real-div-zero", None)]:
    for vv in (1, 2, 3):
        if (i, vv) in ch:
            lean = re.search(r"```lean\n(.*?)```", V[("lean", vv, i)]["user"], re.S).group(1).strip()
            orig = re.search(r"```lean\n(.*?)```", V[("orig", 0, i)]["user"], re.S).group(1).strip()
            print(f"  {i} original:  {orig}\n  {i} v{vv}:       {lean}")
            break
