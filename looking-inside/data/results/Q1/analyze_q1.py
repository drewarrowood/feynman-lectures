import json, numpy as np
from scipy.stats import wilcoxon, spearmanr, binomtest
R = [json.loads(l) for l in open("q1.jsonl")]
def later(r, which, Ls=range(20, 37)): return float(np.mean([x[which] for x in r["later"] if x["L"] in Ls]))
cells = {}
for r in R: cells.setdefault((r["pair"], r["recipient"], r["k"]), []).append(r)
rows = []
for (pair, rec, k), X in cells.items():
    real = next(x for x in X if x["arm"] == "real"); rnd = [x for x in X if x["arm"].startswith("random")]; un = next(x for x in X if x["arm"] == "unrelated_donor")
    g = lambda x: x["frac_logit_gap_moved"]
    rows.append(dict(pair=pair, recipient=rec, k=k, ld_rec=real["ld_recipient"], ld_don=real["ld_donor"], ld_patched=real["ld_patched"],
                     gap_moved_real=g(real), gap_moved_random_mean=float(np.mean([g(x) for x in rnd])), gap_moved_unrelated=g(un),
                     flip_real=real["verdict_flipped"], flip_random=sum(x["verdict_flipped"] for x in rnd), flip_unrelated=un["verdict_flipped"],
                     outsideV_closed_real=later(real, "frac_closed_outside_V"), outsideV_closed_random=float(np.mean([later(x, "frac_closed_outside_V") for x in rnd])),
                     outsideV_closed_unrelated=later(un, "frac_closed_outside_V"),
                     full_closed_real=later(real, "frac_closed_full"), full_closed_random=float(np.mean([later(x, "frac_closed_full") for x in rnd])),
                     outsideV_closed_real_L36=later(real, "frac_closed_outside_V", [36]), suffix_tokens=real["suffix_tokens"]))
json.dump(rows, open("q1_cells.json", "w"), indent=0)
S = {}
for k in [1, 2, 4, 8]:
    X = [r for r in rows if r["k"] == k]
    d_out = [r["outsideV_closed_real"] - r["outsideV_closed_random"] for r in X]
    d_gap = [r["gap_moved_real"] - r["gap_moved_random_mean"] for r in X if r["gap_moved_real"] is not None]
    S[f"k={k}"] = dict(n_cells=len(X), median_gap_moved_real=float(np.median([r["gap_moved_real"] for r in X])), median_gap_moved_random=float(np.median([r["gap_moved_random_mean"] for r in X])),
                       median_gap_moved_unrelated=float(np.median([r["gap_moved_unrelated"] for r in X])),
                       verdict_flips_real=sum(r["flip_real"] for r in X), verdict_flips_random=f"{sum(r['flip_random'] for r in X)}/{10*len(X)}", verdict_flips_unrelated=sum(r["flip_unrelated"] for r in X),
                       median_outsideV_closed_real=float(np.median([r["outsideV_closed_real"] for r in X])), median_outsideV_closed_random=float(np.median([r["outsideV_closed_random"] for r in X])),
                       median_outsideV_closed_unrelated=float(np.median([r["outsideV_closed_unrelated"] for r in X])),
                       wilcoxon_outsideV_real_vs_random_p=float(wilcoxon(d_out).pvalue), wilcoxon_gap_real_vs_random_p=float(wilcoxon(d_gap).pvalue),
                       median_full_closed_real=float(np.median([r["full_closed_real"] for r in X])))
# growth with k: per (pair, recipient), Spearman of outsideV effect vs k; count positive
gro = []
for key in set((r["pair"], r["recipient"]) for r in rows):
    X = sorted([r for r in rows if (r["pair"], r["recipient"]) == key], key=lambda r: r["k"])
    gro.append(spearmanr([r["k"] for r in X], [r["outsideV_closed_real"] for r in X]).statistic)
S["growth_with_k"] = dict(n_series=len(gro), n_positive_rho=int(sum(g > 0 for g in gro if g == g)), median_rho=float(np.nanmedian(gro)),
                          sign_test_p=float(binomtest(int(sum(g > 0 for g in gro if g == g)), int(sum(g == g and g != 0 for g in gro)), 0.5).pvalue))
dar = [r for r in rows if r["pair"].startswith("darapti")]
S["darapti_cells"] = [{k: (round(v, 3) if isinstance(v, float) else v) for k, v in r.items()} for r in sorted(dar, key=lambda r: (r["recipient"], r["k"]))]
json.dump(S, open("q1_summary.json", "w"), indent=1)
print(json.dumps(S, indent=1))
