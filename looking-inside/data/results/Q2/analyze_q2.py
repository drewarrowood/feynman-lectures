import json, numpy as np, collections
from scipy.stats import binomtest, wilcoxon, mannwhitneyu
R = [json.loads(l) for l in open("q2.jsonl")]
INV = sorted(set(r["id"] for r in R if r["set"] == "invalid")); VAL = sorted(set(r["id"] for r in R if r["set"] == "valid"))
S = dict(invalid_items=INV, valid_items=VAL)
def key(r): return json.dumps(r["comps"])
# singles
sing = [r for r in R if r["arm"] == "single"]
by = collections.defaultdict(dict)
for r in sing: by[key(r)][r["id"]] = r
comp_rows = []
for k, d in by.items():
    inv = [d[i] for i in INV]; val = [d[i] for i in VAL]
    comp_rows.append(dict(comp=json.loads(k)[0], inv_flips=sum(x["flipped"] for x in inv), val_flips=sum(x["flipped"] for x in val),
                          inv_mean_dld=float(np.mean([x["d_ld"] for x in inv])), val_mean_dld=float(np.mean([x["d_ld"] for x in val]))))
# noticer score: shift toward accept (negative d_ld) on invalid beyond that on valid
for c in comp_rows: c["noticer_score"] = -(c["inv_mean_dld"] - c["val_mean_dld"])
comp_rows.sort(key=lambda c: -c["noticer_score"])
S["singles"] = dict(n_components=len(comp_rows), components_flipping_any_invalid=sum(c["inv_flips"] > 0 for c in comp_rows),
                    total_invalid_flips=sum(c["inv_flips"] for c in comp_rows), total_invalid_cells=len(comp_rows) * len(INV),
                    components_flipping_any_valid=sum(c["val_flips"] > 0 for c in comp_rows), total_valid_flips=sum(c["val_flips"] for c in comp_rows),
                    total_valid_cells=len(comp_rows) * len(VAL),
                    flipping_components=[c for c in comp_rows if c["inv_flips"] > 0 or c["val_flips"] > 0],
                    top10_noticer_score=comp_rows[:10], median_abs_inv_dld=float(np.median([abs(c["inv_mean_dld"]) for c in comp_rows])))
# groups vs random matched groups
def arm_stats(arm):
    X = [r for r in R if r["arm"] == arm]
    g = collections.defaultdict(dict)
    for r in X: g[key(r)][r["id"]] = r
    inv_fl = sum(r["flipped"] for r in X if r["set"] == "invalid"); val_fl = sum(r["flipped"] for r in X if r["set"] == "valid")
    ns = [-(np.mean([d[i]["d_ld"] for i in INV]) - np.mean([d[i]["d_ld"] for i in VAL])) for d in g.values()]
    return dict(n_sets=len(g), invalid_flips=f"{inv_fl}/{len(g)*len(INV)}", valid_flips=f"{val_fl}/{len(g)*len(VAL)}",
                mean_inv_dld=float(np.mean([r["d_ld"] for r in X if r["set"] == "invalid"])), mean_val_dld=float(np.mean([r["d_ld"] for r in X if r["set"] == "valid"])),
                noticer_scores=ns)
G, GR = arm_stats("group"), arm_stats("group_random")
S["groups_4heads"] = {k: v for k, v in G.items() if k != "noticer_scores"}; S["groups_random_matched"] = {k: v for k, v in GR.items() if k != "noticer_scores"}
S["groups_vs_random_noticer_score_mannwhitney_p"] = float(mannwhitneyu(G["noticer_scores"], GR["noticer_scores"], method="asymptotic").pvalue)
S["groups_max_noticer_score"] = float(max(G["noticer_scores"])); S["random_groups_max_noticer_score"] = float(max(GR["noticer_scores"]))
# decay curve
dec = {}
for k in [1, 2, 4, 8, 16, 32, 64, 128]:
    X = [r for r in R if r["arm"] == f"decay_k{k}"]
    dec[k] = dict(invalid_flip_rate=float(np.mean([r["flipped"] for r in X if r["set"] == "invalid"])), valid_flip_rate=float(np.mean([r["flipped"] for r in X if r["set"] == "valid"])),
                  mean_inv_dld=float(np.mean([r["d_ld"] for r in X if r["set"] == "invalid"])), mean_val_dld=float(np.mean([r["d_ld"] for r in X if r["set"] == "valid"])),
                  n=len(X))
S["graceful_decay_random_k"] = dec
# per-item: does any single component flip it?
S["single_flips_per_invalid_item"] = {i: sum(r["flipped"] for r in sing if r["id"] == i) for i in INV}
S["single_flips_per_valid_item"] = {i: sum(r["flipped"] for r in sing if r["id"] == i) for i in VAL}
json.dump(S, open("q2_summary.json", "w"), indent=1)
print(json.dumps({k: v for k, v in S.items() if k not in ("singles",)}, indent=1))
print(json.dumps({k: v for k, v in S["singles"].items() if k not in ("top10_noticer_score", "flipping_components")}, indent=1))
print("flipping comps:", [(c["comp"], c["inv_flips"], c["val_flips"], round(c["inv_mean_dld"], 2), round(c["val_mean_dld"], 2)) for c in S["singles"]["flipping_components"]])
print("top noticer:", [(c["comp"], round(c["noticer_score"], 2), c["inv_flips"]) for c in S["singles"]["top10_noticer_score"]])
