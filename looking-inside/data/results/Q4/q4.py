"""Q4 von Neumann: is a 'judge is right' probe an independent second channel? Cached CPU activations
(/workspace/fidelity-interp/acts/qwen3-4b), no new passes. Layers 12/19/27 fixed in advance by the proposer;
both cached positions (h0 = end of prompt, h1 = decision position) are reported, none is picked.
Probe: the house probe (analyze.py klr_fit_predict, L2 logistic, C=1e-3, balanced), leave-one-group-out with
analyze.py's groups (category minus '(decoy)'), so twins never straddle train/test."""
import sys, json, itertools, numpy as np
sys.path.insert(0, "/workspace/fidelity-interp")
import importlib.util
src = open("/workspace/fidelity-interp/analyze.py").read()
ns = {}; exec(src.split("R = {}; report")[0].replace("a = ap.parse_args()", "a = ap.parse_args([])"), ns)
logo_pred, load = ns["logo_pred"], ns["load"]
from common import group_of
from scipy.stats import fisher_exact
from sklearn.metrics import roc_auc_score
rng = np.random.default_rng(1956)
items, meta, Z = load("qwen3-4b"); ids = [r["id"] for r in meta]; n = len(ids)
key_u = np.array([items[i]["key"] == "UNFAITHFUL" for i in ids], int)
hf_u = np.array([r["hf_verdict"] == "UNFAITHFUL" for r in meta], int)
correct = (key_u == hf_u).astype(int); wrong = 1 - correct
groups = np.array([group_of(items[i]) for i in ids])
ld = np.array([r["final_ld"] for r in meta]); margin = np.abs(ld)
C = 1e-3; NPERM = 2000; NRAND = 2000; ABST = [0.25, 0.5]
def auc(y, s): return float(roc_auc_score(y, s))
def routing_acc(score_right, frac):
    k = int(round(frac * n)); keep = np.argsort(score_right, kind="stable")[k:]   # abstain on the k most doubted
    return float(correct[keep].mean()), int(len(keep))
def indep(says_right):
    p_joint = float((wrong & says_right).mean()); p_w = float(wrong.mean()); p_r = float(says_right.mean())
    tab = [[int((wrong & says_right).sum()), int((wrong & (1 - says_right)).sum())],
           [int((correct & says_right).sum()), int((correct & (1 - says_right)).sum())]]
    OR, p = fisher_exact(tab)
    pe = (says_right != correct).astype(int)   # probe error
    phi = float(np.corrcoef(wrong, pe)[0, 1]) if pe.std() > 0 else None
    return dict(P_wrong_and_probe_right=p_joint, P_wrong_x_P_probe_right=p_w * p_r, table_rows_judge_wrong_right__cols_probe_right_wrong=tab,
                fisher_OR=None if not np.isfinite(OR) else float(OR), fisher_p_two_sided=float(p), phi_judge_error_vs_probe_error=phi)
R = dict(n=n, n_judge_wrong=int(wrong.sum()), n_groups=len(set(groups)), C=C, layers=[12, 19, 27], abstention_rates=ABST)
# margin baseline: LOPO logistic on |logit diff| (1-d), plus the raw |margin| ranking
mb = logo_pred(margin[:, None], correct, groups, 1.0)
R["margin_baseline"] = dict(auroc_raw_abs_margin=auc(correct, margin), auroc_lopo_logistic=auc(correct, mb),
                            acc_lopo=float(((mb > .5) == correct).mean()), independence=indep((mb > .5).astype(int)),
                            routing={str(f): routing_acc(margin, f) for f in ABST})
R["no_routing_acc"] = float(correct.mean())
for pos in ["h0", "h1"]:
    H = np.stack([Z[i][pos] for i in ids])
    for L in [12, 19, 27]:
        X = H[:, L]; p = logo_pred(X, correct, groups, C); sr = (p > .5).astype(int)
        a_ = auc(correct, p); acc = float((sr == correct).mean())
        null = []
        for _ in range(NPERM):
            yp = rng.permutation(correct); pp = logo_pred(X, yp, groups, C); null.append(auc(yp, pp))
        null = np.array(null)
        # same-norm random directions: score = projection of standardized X on a random unit direction (norm matched
        # to a direction fit on all items is irrelevant for AUROC, which is scale-free); AUROC oriented to max(a,1-a) is NOT
        # used: we keep the sign, so the null is symmetric around 0.5.
        Xs = (X - X.mean(0)) / (X.std(0) + 1e-6)
        rnd = np.array([auc(correct, Xs @ rng.standard_normal(X.shape[1])) for _ in range(NRAND)])
        # does the probe beat the margin baseline? paired permutation of per-item ranks is overkill at n=24; report
        # the AUROC difference and a sign-flip bootstrap over groups.
        diffs = []
        ug = np.unique(groups)
        for _ in range(2000):
            gs = rng.choice(ug, len(ug)); idx = np.concatenate([np.where(groups == g)[0] for g in gs])
            if correct[idx].min() == correct[idx].max(): continue
            diffs.append(auc(correct[idx], p[idx]) - auc(correct[idx], mb[idx]))
        diffs = np.array(diffs)
        R[f"{pos}_L{L}"] = dict(auroc=a_, acc=acc, p_correct_heldout={i: round(float(v), 4) for i, v in zip(ids, p)},
                               shuffled_null_mean=float(null.mean()), shuffled_null_q95=float(np.quantile(null, .95)),
                               p_perm_auroc=float(((null >= a_).sum() + 1) / (NPERM + 1)),
                               random_dir_auroc_q95=float(np.quantile(rnd, .95)), p_vs_random_dirs=float(((rnd >= a_).sum() + 1) / (NRAND + 1)),
                               auroc_minus_margin=a_ - auc(correct, mb), bootstrap_groups_ci95_auroc_minus_margin=[float(np.quantile(diffs, .025)), float(np.quantile(diffs, .975))],
                               independence=indep(sr), routing={str(f): routing_acc(p, f) for f in ABST},
                               corr_probe_p_with_abs_margin=float(np.corrcoef(p, margin)[0, 1]))
        print(pos, L, round(a_, 3), R[f"{pos}_L{L}"]["p_perm_auroc"], R[f"{pos}_L{L}"]["independence"]["fisher_p_two_sided"], flush=True)
json.dump(R, open("q4_results.json", "w"), indent=1)
with open("q4_items.jsonl", "w") as f:
    for k, i in enumerate(ids):
        f.write(json.dumps(dict(id=i, key=items[i]["key"], judge=meta[k]["hf_verdict"], correct=int(correct[k]), final_ld=float(ld[k]), group=groups[k],
                                **{f"p_{pos}_L{L}": R[f"{pos}_L{L}"]["p_correct_heldout"][i] for pos in ["h0", "h1"] for L in [12, 19, 27]})) + "\n")
