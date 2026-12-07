"""Q8 Leibniz mill test. Verdict direction = logistic probe on the model's own verdict at readout 24 (residual after
24 decoder layers, decision position), fit on GPU activations of all 24 items (probe24.npz). Components: every attention
head (o_proj input slice) and MLP in decoder layers 0-23 (the 24 layers that feed readout 24).
Attribution = sum over positions of grad(probe score) . (activation - mean). Mean ablation at all positions, means over
all positions of the 24 plain prompts."""
import itertools, random
from lib import *
P = np.load(HERE / "probe24.npz"); W = torch.tensor(P["w"], device=DEV); B0 = float(P["b"])
m = M("qwen3-4b"); RL = 24; LAY = range(RL)
COMPS = [("mlp", L) for L in LAY] + [("head", L, h) for L in LAY for h in range(m.nH)]
builds = {it["id"]: m.item_build(it) for it in ITEMS24}
means = component_means(m, list(builds.values()))
def run_probe(b, comps=()):
    cap = {}
    h = m.layers[RL - 1].register_forward_hook(lambda mod, i, o: cap.__setitem__("x", (o[0] if isinstance(o, tuple) else o)[0, b["P1"]].float()))
    with ablate(m, comps, means):
        r = m.run(b)
    h.remove()
    return r["ld"], float(cap["x"] @ W + B0)
def attribution(b):
    acts = {}; hs = []
    def emb_hook(mod, i, o): return o.requires_grad_(True)
    hs.append(m.lm.embed_tokens.register_forward_hook(emb_hook))
    for L in LAY:
        def pre(mod, args, L=L): args[0].retain_grad(); acts[("attn", L)] = args[0]
        def mo(mod, i, o, L=L): o.retain_grad(); acts[("mlp", L)] = o
        hs.append(m.layers[L].self_attn.o_proj.register_forward_pre_hook(pre)); hs.append(m.layers[L].mlp.register_forward_hook(mo))
    cap = {}
    hs.append(m.layers[RL - 1].register_forward_hook(lambda mod, i, o: cap.__setitem__("x", (o[0] if isinstance(o, tuple) else o)[0, b["P1"]])))
    with torch.enable_grad():
        try:
            class Stop(Exception): pass
            hs.append(m.layers[RL].register_forward_pre_hook(lambda *a: (_ for _ in ()).throw(Stop())))
            try: m.model(input_ids=torch.tensor([b["ids"]], device=DEV), use_cache=False)
            except Stop: pass
            s = cap["x"].float() @ W + B0; s.backward()
        finally:
            for h in hs: h.remove()
    A = {}
    for L in LAY:
        x, g = acts[("attn", L)][0].float(), acts[("attn", L)].grad[0].float()
        for hh in range(m.nH):
            sl = slice(hh * m.hd, (hh + 1) * m.hd)
            A[("head", L, hh)] = float(((x[:, sl] - means[("head", L, hh)].float()) * g[:, sl]).sum())
        x, g = acts[("mlp", L)][0].float(), acts[("mlp", L)].grad[0].float()
        A[("mlp", L)] = float(((x - means[("mlp", L)].float()) * g).sum())
    return float(s), A
@torch.no_grad()
def comp_norms(b):   # mean over positions of ||activation - mean|| per component (for norm matching)
    acts = {}; hs = []
    for L in LAY:
        hs.append(m.layers[L].self_attn.o_proj.register_forward_pre_hook(lambda mod, a, L=L: acts.__setitem__(("attn", L), a[0][0].float())))
        hs.append(m.layers[L].mlp.register_forward_hook(lambda mod, i, o, L=L: acts.__setitem__(("mlp", L), o[0].float())))
    with hooks(hs): m.model(input_ids=torch.tensor([b["ids"]], device=DEV), use_cache=False)
    N = {}
    for L in LAY:
        for hh in range(m.nH):
            sl = slice(hh * m.hd, (hh + 1) * m.hd); N[("head", L, hh)] = float((acts[("attn", L)][:, sl] - means[("head", L, hh)].float()).norm(dim=-1).mean())
        N[("mlp", L)] = float((acts[("mlp", L)] - means[("mlp", L)].float()).norm(dim=-1).mean())
    return N
def mill(items, top, tag):
    """singles, all pairs, all six, on each item. effect = shift AWAY from the item's clean verdict (positive = verdict weakened)."""
    rows = []
    for iid in items:
        b = builds[iid]; ld0, s0 = run_probe(b); sg = 1 if ld0 > 0 else -1
        sets = [(c,) for c in top] + list(itertools.combinations(top, 2)) + [tuple(top)]
        for S in sets:
            ld, s = run_probe(b, list(S))
            rows.append(dict(tag=tag, id=iid, key=BYID[iid]["key"], clean_ld=ld0, clean_probe=s0, set=[list(c) for c in S], k=len(S),
                             ld=ld, probe=s, eff_ld=sg * (ld0 - ld), eff_probe=sg * (s0 - s), flipped=(ld > 0) != (ld0 > 0)))
    return rows
def decompose(rows, top):
    out = {}
    for iid in sorted(set(r["id"] for r in rows)):
        R = [r for r in rows if r["id"] == iid]; key = lambda S: tuple(tuple(c) for c in S)
        E = {key(r["set"]): r for r in R}
        for meas in ["eff_ld", "eff_probe"]:
            s = {c: E[key([list(c)])][meas] for c in top}
            p = {(a, b): E[key([list(a), list(b)])][meas] for a, b in itertools.combinations(top, 2)}
            J = E[key([list(c) for c in top])][meas]
            pred1 = sum(s.values()); pred2 = sum(p.values()) - 4 * sum(s.values())   # 2nd-order inclusion-exclusion
            out[f"{iid}|{meas}"] = dict(joint=J, singles_sum=pred1, singles_plus_pairs=pred2,
                                        frac_singles=pred1 / J if abs(J) > 1e-9 else None, frac_singles_pairs=pred2 / J if abs(J) > 1e-9 else None,
                                        sum_pair_interactions=pred2 - pred1)
    return out
out = pathlib.Path("/root/out/Q8"); out.mkdir(parents=True, exist_ok=True)
for fn in out.glob("*.jsonl"): fn.unlink()
ARMS = {"primary_quant_realdiv": [("quant-swap", "quant-ok"), ("real-div-zero", "real-div-ok")],
        "secondary_darapti_quant": [("darapti-noimport", "darapti-import"), ("quant-swap", "quant-ok")]}
rng = random.Random(1714)
summary = {}
for arm, pairs in ARMS.items():
    attr = {}
    for pr in pairs:
        for iid in pr:
            s, A = attribution(builds[iid]); attr[iid] = A
            jdump(out / "attribution.jsonl", [dict(arm=arm, id=iid, probe=s, top20=sorted(([list(c), a] for c, a in A.items()), key=lambda t: -abs(t[1]))[:20])])
    norms = {iid: comp_norms(builds[iid]) for pr in pairs for iid in pr}
    for rank_pair, test_pair in [(pairs[0], pairs[1]), (pairs[1], pairs[0])]:
        # rank by attribution toward each item's own verdict, summed over the ranking pair
        sc = {c: sum((1 if run_probe(builds[i])[0] > 0 else -1) * attr[i][c] for i in rank_pair) for c in COMPS}
        top = sorted(COMPS, key=lambda c: -sc[c])[:6]
        tag = f"{arm}|rank={'+'.join(rank_pair)}"
        rows = mill(list(test_pair), top, tag + "|test_heldout") + mill(list(rank_pair), top, tag + "|test_insample")
        # random controls: 5 sets, each comp matched by type and layer (heads: same layer, among the 8 nearest in norm;
        # MLPs: the MLP of the nearest other layer by norm, within +-3 layers), not in top
        nr = {c: np.mean([norms[i][c] for pr in pairs for i in pr]) for c in COMPS}
        for d in range(5):
            rs = []
            for c in top:
                if c[0] == "head":
                    cand = sorted([x for x in COMPS if x[0] == "head" and x[1] == c[1] and x not in top and x not in rs], key=lambda x: abs(nr[x] - nr[c]))[:8]
                else:
                    cand = sorted([x for x in COMPS if x[0] == "mlp" and 0 < abs(x[1] - c[1]) <= 3 and x not in top and x not in rs], key=lambda x: abs(nr[x] - nr[c]))[:2]
                rs.append(rng.choice(cand))
            rows += mill(list(test_pair), rs, tag + f"|random{d}_heldout")
        jdump(out / "q8.jsonl", rows)
        for sub in sorted(set(r["tag"] for r in rows)):
            ts = top if "random" not in sub else [tuple(c) for c in rows[[r["tag"] for r in rows].index(sub)]["set"]][:0] or None
            R = [r for r in rows if r["tag"] == sub]
            tops = [tuple(x) for x in max(R, key=lambda r: r["k"])["set"]]
            summary[sub] = dict(components=[list(c) for c in tops], decomposition=decompose(R, tops),
                                any_flip={i: any(r["flipped"] for r in R if r["id"] == i and r["k"] == 6) for i in set(r["id"] for r in R)})
        summary[tag + "|top6"] = [[list(c), sc[c], nr[c]] for c in top]
        print(tag, [list(c) for c in top], flush=True)
json.dump(summary, open(out / "q8_summary.json", "w"), indent=1)
print("done")
