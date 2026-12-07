import json, itertools, numpy as np
from scipy.stats import binomtest
R = [json.loads(l) for l in open("q5.jsonl")]
ids = list(dict.fromkeys(r["id"] for r in R)); key = {r["id"]: r["key"] for r in R}
def vec(kind, v, temp=0.0):
    out = []
    for i in ids:
        x = [r for r in R if r["id"] == i and r["kind"] == kind and r["v"] == v and r["temp"] == temp]; assert len(x) == 1, (i, kind, v, temp)
        out.append(x[0]["verdict"])
    return out
orig = vec("orig", 0)
trios = {"lean_restatements": [vec("lean", v) for v in (1, 2, 3)], "english_paraphrases": [vec("eng", v) for v in (1, 2, 3)],
         "reask_temp0": [vec("reask", v) for v in (1, 2, 3)], "reask_temp0.7": [vec("reask", v, 0.7) for v in (1, 2, 3)]}
trios["lean_plus_english_6"] = trios["lean_restatements"] + trios["english_paraphrases"]
err = lambda V: np.array([v != key[i] for v, i in zip(V, ids)], int)
def phi(a, b):
    if a.std() == 0 or b.std() == 0: return None
    return float(np.corrcoef(a, b)[0, 1])
S = dict(n_items=len(ids), original_error=float(err(orig).mean()), original_errors=int(err(orig).sum()),
         independent_majority_error_at_1_3=7 / 27)
for name, T in trios.items():
    E = [err(V) for V in T]
    unparsed = sum(v == "UNPARSED" for V in T for v in V)
    pc = [phi(a, b) for a, b in itertools.combinations(E, 2)]
    votes = np.array([[v == "UNFAITHFUL" for v in V] for V in T]).sum(0)
    k = len(T); maj = np.where(votes * 2 > k, "UNFAITHFUL", np.where(votes * 2 < k, "FAITHFUL", "TIE"))
    maj_err = np.array([m != key[i] for m, i in zip(maj, ids)], int)
    agree_orig = [float(np.mean([a == b for a, b in zip(V, orig)])) for V in T]
    S[name] = dict(k=k, per_variant_error=[float(e.mean()) for e in E], mean_error=float(np.mean([e.mean() for e in E])),
                   pairwise_error_phi=pc, mean_pairwise_phi=None if None in pc else float(np.mean(pc)),
                   P_both_wrong_mean=float(np.mean([(a & b).mean() for a, b in itertools.combinations(E, 2)])),
                   P_wrong_squared=float(np.mean([e.mean() for e in E]) ** 2),
                   majority_errors=int(maj_err.sum()), majority_error=float(maj_err.mean()), ties=int((maj == "TIE").sum()),
                   p_binom_majority_error_le_7_27=float(binomtest(int(maj_err.sum()), len(ids), 7 / 27, alternative="less").pvalue),
                   unanimous_items=int(sum(len(set(V[j] for V in T)) == 1 for j in range(len(ids)))), unparsed=unparsed,
                   agreement_with_original=agree_orig)
    if k == 3: S[name]["items_changed_vs_original_any_variant"] = [i for j, i in enumerate(ids) if any(V[j] != orig[j] for V in T)]
json.dump(S, open("q5_summary.json", "w"), indent=1)
for k, v in S.items(): print(k, v)
