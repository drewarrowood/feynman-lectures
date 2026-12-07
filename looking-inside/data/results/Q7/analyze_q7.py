import json, numpy as np
from scipy.stats import mannwhitneyu, binomtest
R = [json.loads(l) for l in open("q7.jsonl")]; Q = [r for r in R if r["who"] == "qwen" and r["what"] != "pair_plain"]
def cat(r):
    if r["what"] == "ordinary": return "ordinary"
    return ("selfref_" if r["what"] == "selfref" else "matched_") + r["kind"]
S = {}
for cond in "AB":
    for c in ["ordinary", "selfref_liar", "selfref_truthteller", "matched_liar", "matched_truthteller"]:
        X = [r for r in Q if r["cond"] == cond and cat(r) == c]
        if not X: continue
        withtruth = [r for r in X if r.get("truth")]
        items = sorted(set(r["item"] for r in X))
        flips = sum(len(set(r["verdict"] for r in X if r["item"] == i)) > 1 for i in items)
        d = dict(n=len(X), n_items=len(items), mean_abs_ld=float(np.mean([abs(r["ld"]) for r in X])), median_abs_ld=float(np.median([abs(r["ld"]) for r in X])),
                 frac_UNFAITHFUL=float(np.mean([r["verdict"] == "UNFAITHFUL" for r in X])), items_with_paraphrase_flip=flips)
        if withtruth: d.update(acc=float(np.mean([r["verdict"] == r["truth"] for r in withtruth])), n_scored=len(withtruth),
                               correct=int(sum(r["verdict"] == r["truth"] for r in withtruth)))
        if cond == "B" and c.startswith("selfref"): d["self_consistent"] = int(sum(bool(r["self_consistent"]) for r in X))
        S[f"{cond}|{c}"] = d
absld = lambda cond, c: [abs(r["ld"]) for r in Q if r["cond"] == cond and cat(r) == c]
T = {}
for a, b in [(("B", "selfref_liar"), ("A", "selfref_liar")), (("B", "selfref_liar"), ("B", "matched_liar")), (("B", "selfref_truthteller"), ("A", "selfref_truthteller")),
             (("B", "ordinary"), ("A", "ordinary"))]:
    x, y = absld(*a), absld(*b); u = mannwhitneyu(x, y, alternative="two-sided", method="exact")
    T[f"|ld| {a} vs {b}"] = dict(median_x=float(np.median(x)), median_y=float(np.median(y)), U=float(u.statistic), p_exact_two_sided=float(u.pvalue))
accA = [r["verdict"] == r["truth"] for r in Q if r["cond"] == "A" and r.get("truth")]
T["A overall accuracy vs 0.5 (binomial, two-sided)"] = dict(k=int(sum(accA)), n=len(accA), p=float(binomtest(int(sum(accA)), len(accA), 0.5).pvalue))
json.dump(dict(summary=S, tests=T), open("q7_summary.json", "w"), indent=1)
for k, v in S.items(): print(k, {a: (round(b, 3) if isinstance(b, float) else b) for a, b in v.items()})
for k, v in T.items(): print(k, {a: (round(b, 4) if isinstance(b, float) else b) for a, b in v.items()})
