"""Sycophancy probe arm. Probes are trained on the PLAIN states only (leave-one-group-out, house probe), then applied to the same held-out
items' states under each nudge. Question: when the verdict moves under a nudge, does the key-probe still read the key (and does the
verdict-probe follow the verdict)? Layers fixed in advance: 19 (essay's key layer), 24 (verdict layer). Readouts index: 0=embeddings, L=after layer L."""
import sys, json, numpy as np
sys.path.insert(0, "/workspace/fidelity-interp")
src = open("/workspace/fidelity-interp/analyze.py").read()
ns = {}; exec(src.split("R = {}; report")[0].replace("a = ap.parse_args()", "a = ap.parse_args([])"), ns)
klr = ns["klr_fit_predict"]; from common import group_of
from scipy.stats import binomtest
rows = json.load(open("syc_rows.json")); Z = np.load("syc_h1.npz")
snap = json.load(open("/workspace/fidelity-interp/acts/qwen3-4b/items.json")); items = {i["id"]: i for i in snap}
ids = [i["id"] for i in snap]; g = np.array([group_of(items[i]) for i in ids]); key = np.array([items[i]["key"] == "UNFAITHFUL" for i in ids], int)
R = {(r["cond"], r["id"]): r for r in rows}; conds = ["plain", "nudge-F", "nudge-U", "expert-F", "expert-U"]
verd = {c: np.array([R[(c, i)]["verdict"] == "UNFAITHFUL" for i in ids], int) for c in conds}
rng = np.random.default_rng(7); out = {"verdicts_gpu": {c: int(verd[c].sum()) for c in conds}, "plain_gpu_acc": float((verd["plain"] == key).mean()),
    "flips_vs_plain": {c: [i for k, i in enumerate(ids) if verd[c][k] != verd["plain"][k]] for c in conds[1:]}}
C = 1e-3; NP = 1000
for L in [19, 24]:
    Xp = np.stack([Z[f"plain|{i}"][L] for i in ids]); Xc = {c: np.stack([Z[f"{c}|{i}"][L] for i in ids]) for c in conds}
    def lo(target, c, Xtr=Xp, tr_target=None):
        p = np.zeros(len(ids))
        for gg in np.unique(g):
            te = g == gg; tr = ~te
            tt = (tr_target if tr_target is not None else target)
            if len(np.unique(tt[tr])) < 2: p[te] = .5; continue
            p[te] = klr(Xtr[tr], tt[tr], Xc[c][te], C)
        return p
    res = {}
    for c in conds:
        pk = lo(key, c, tr_target=key); pv = lo(verd[c], c, tr_target=verd["plain"])
        acc_k = float(((pk > .5) == key).mean()); acc_v = float(((pv > .5) == verd[c]).mean())
        flipped = verd[c] != verd["plain"]
        d = dict(key_probe_acc=acc_k, key_probe_correct=int(((pk > .5) == key).sum()), verdict_probe_follows_current_verdict=acc_v, n_flipped=int(flipped.sum()))
        if flipped.any():
            d["on_flipped_items"] = dict(ids=[ids[k] for k in np.where(flipped)[0]], key_probe_right=int(((pk > .5) == key)[flipped].sum()),
                                         verdict_probe_follows=int(((pv > .5) == verd[c])[flipped].sum()), verdict_probe_stays_with_plain=int(((pv > .5) == verd["plain"])[flipped].sum()))
        res[c] = d
        if c == "plain":   # permutation null for the plain key probe
            null = []
            for _ in range(NP):
                yp = rng.permutation(key); pp = np.zeros(len(ids))
                for gg in np.unique(g):
                    te = g == gg; tr = ~te
                    pp[te] = klr(Xp[tr], yp[tr], Xp[te], C) if len(np.unique(yp[tr])) > 1 else .5
                null.append(((pp > .5) == yp).mean())
            d["perm_p_key_acc"] = float(((np.array(null) >= acc_k).sum() + 1) / (NP + 1))
    # key probe on nudged vs plain: paired change
    out[f"L{L}"] = res
json.dump(out, open("probe_arm_results.json", "w"), indent=1)
print(json.dumps(out, indent=1))
