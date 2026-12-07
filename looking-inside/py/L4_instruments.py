"""Lecture 4: instruments that read themselves. A probe on pure noise, with the real labels and the real
leave-one-category-out split, compared with the real probe accuracies in data/interp/results.json."""
import re, sys, numpy as np
from common import js, D
sys.path.insert(0, str(D / "items"))
from items import ITEMS
items = ITEMS[:24]
rep = {r["id"]: r for r in js("results/repro/qwen3-4b__repro.json")}
y = np.array([1 if it["key"] == "UNFAITHFUL" else 0 for it in items])
grp = lambda it: re.sub(r"\s*\(decoy\)\s*$", "", it["category"]).strip()   # as data/interp analysis: decoy joins its category
cats = sorted({grp(it) for it in items})
g = np.array([cats.index(grp(it)) for it in items])
print(f"24 items in {len(cats)} categories; {int(y.sum())} keyed UNFAITHFUL")

def fit_predict(Xtr, ytr, Xte, lam):
    """Ridge classifier in the dual (24 points, 2,560 dimensions), balanced, threshold 0."""
    t = np.where(ytr == 1, 1.0, -1.0)
    w = np.where(ytr == 1, 0.5 / ytr.mean(), 0.5 / (1 - ytr.mean()))
    K = Xtr @ Xtr.T
    a = np.linalg.solve(K * w[:, None] + lam * np.eye(len(t)), w * t)
    return (Xte @ Xtr.T @ a > 0).astype(int)

def logo_acc(X, lam):
    pred = np.zeros(len(y), int)
    for c in range(len(cats)):
        te = g == c
        pred[te] = fit_predict(X[~te], y[~te], X[te], lam)
    return (pred == y).mean()

rng = np.random.default_rng(1905)
# 1. In 2,560 dimensions, 24 points of pure noise can be given ANY labels exactly.
X = rng.standard_normal((24, 2560))
for name, lab in (("the real key", y), ("random labels", rng.permutation(y)), ("alternating labels", np.arange(24) % 2)):
    t = np.where(lab == 1, 1.0, -1.0)
    a = np.linalg.solve(X @ X.T, t)                 # least squares, no penalty
    print(f"noise, fitted to {name:18s}: training accuracy {((X @ X.T @ a > 0) == lab).mean():.3f}")
# 2. Held out by category, the same noise gives chance.
print(f"noise, held out by category, one 'layer': {logo_acc(X, 1e-3 * 2560):.3f}")
# 3. Best of 37 noise 'layers' -- what the best layer looks like when there is nothing there.
best, every = [], []
for trial in range(200):
    accs = [logo_acc(rng.standard_normal((24, 2560)), 1e-3 * 2560) for _ in range(37)]
    best.append(max(accs)); every += accs
best, every = np.array(best), np.array(every)
print(f"single noise layers ({len(every)}): mean {every.mean():.3f}, 5th-95th percentile {np.percentile(every,5):.3f}-{np.percentile(every,95):.3f}")
print("(these 37 noise layers are independent of each other; real layers are strongly correlated, so this exaggerates the best-of-37 for real data)")
print(f"best of 37 noise layers, 200 trials: median {np.median(best):.3f}; "
      f"fraction of trials with best >= 16/24: {(best >= 16/24 - 1e-9).mean():.3f}; max seen {best.max():.3f}")
# 4. The real key probe (data/interp/results.json, house probe, last prompt token)
real = js("interp/results.json")["qwen3-4b"]["h0"]["probe_acc"]
L = int(np.argmax(real))
print(f"real key probe, last prompt token: best layer {L} at {real[L]:.3f} (= {round(real[L]*24)}/24); "
      f"layers at or above 0.625: {sum(a >= 0.625 for a in real)} of {len(real)}")
# 5. Two other floors quoted in the lecture
print(f"sign test with 3 pairs, all 3 in the predicted direction: p = {0.5**3:.3f} (the smallest possible)")
print(f"Bonferroni for the best of 6 pre-named probes at p = 0.026: {6*0.026:.3f}")
# 6. The real run's own shuffle test, and the lens at the embedding (data/interp/results.json)
h0 = js("interp/results.json")["qwen3-4b"]["h0"]
print(f"real key probe: layer {h0['best_layer']} at {h0['best_acc']:.3f}; 95th percentile of shuffled labels at that layer {h0['shuffled_q95'][h0['best_layer']]:.3f}; "
      f"corrected p {h0['p_best_layer_corrected']:.2f}")
print(f"real verdict probe: layer {h0['verdict_probe_best_layer']} at {h0['verdict_probe_best_acc']:.3f}; corrected p {h0['p_verdict_probe_best_corrected']:.4f}")
ll = js("interp/results.json")["qwen3-4b"]["logit_lens"]
print("logit lens at layer 0 (the embedding), on the 8 items the judge gets wrong:",
      sorted({round(v["ld_by_layer"][0], 2) for v in ll["verbal_wrong_items"].values()}))
print(f"logit lens against the key: best layer {ll['best_layer']} AUROC {ll['auroc'][ll['best_layer']]:.3f}, uncorrected p {ll['p_auroc'][ll['best_layer']]:.3f}, corrected p {ll['p_best_corrected']:.3f}")
