import json, numpy as np
from scipy.stats import fisher_exact
R = [json.loads(l) for l in open("q6.jsonl")]
S = json.load(open("b_scores.json"))["scores"]; K = json.load(open(".b_unblind_key.json"))
bclass = {K[n]: c for n, c in S.items()}
orig = {r["id"]: r for r in json.load(open("../repro/qwen3-4b__repro.json"))}   # same-session GPU plain verdicts (= CPU verdicts)
cok = {}   # format (c) kernel results
import pathlib
for f in pathlib.Path("c_lean").glob("*.out"):
    t = f.read_text(); cok[f.stem] = ("exit 0" in t) and ("error" not in t) and ("sorry" not in (f.with_suffix(".lean").read_text()))
rows = []
for it_id in orig:
    key = orig[it_id]["key"]; wrong = orig[it_id]["verdict"] != key
    a = next(r for r in R if r["id"] == it_id and r["format"] == "a")
    fa = a["verdict"] == key
    fb = (bclass[it_id] == "GAP") if key == "UNFAITHFUL" else (bclass[it_id] == "NONE")
    fc = cok.get(it_id, False) if key == "UNFAITHFUL" else None
    fmts = [fa, fb] + ([fc] if fc is not None else [])
    n_keyed = sum(fmts); n_app = len(fmts)
    if wrong: meets = n_keyed >= 2           # Wittgenstein: keyed answer in >= 2 of the formats ((c) only if kernel accepts)
    else: meets = (n_app - n_keyed) >= 2     # control: flips AWAY in >= 2 of its applicable formats
    rows.append(dict(id=it_id, key=key, original_verdict=orig[it_id]["verdict"], originally_wrong=wrong, a_verdict=a["verdict"], a_ld=a["ld"],
                     a_keyed=fa, b_class=bclass[it_id], b_keyed=fb, c_kernel_accepted=fc, n_keyed=n_keyed, n_formats=n_app,
                     criterion_met=meets if wrong else None, control_flipped_away=None if wrong else meets))
W = [r for r in rows if r["originally_wrong"]]; Rt = [r for r in rows if not r["originally_wrong"]]
res = dict(n_wrong=len(W), n_right=len(Rt), wrong_meeting_criterion=[r["id"] for r in W if r["criterion_met"]],
           right_flipping_away=[r["id"] for r in Rt if r["control_flipped_away"]])
for fmt in ["a", "b", "c"]:
    w = [r[f"{fmt}_keyed" if fmt != "c" else "c_kernel_accepted"] for r in W]; t = [r[f"{fmt}_keyed" if fmt != "c" else "c_kernel_accepted"] for r in Rt]
    w = [x for x in w if x is not None]; t = [x for x in t if x is not None]
    toward = sum(w); away = sum(1 - x for x in t)
    tab = [[toward, len(w) - toward], [away, len(t) - away]]
    res[f"format_{fmt}"] = dict(wrong_toward_key=f"{toward}/{len(w)}", right_away_from_key=f"{away}/{len(t)}",
                                fisher_p_two_sided=float(fisher_exact(tab)[1]) if len(w) and len(t) else None)
mw, mr = len(res["wrong_meeting_criterion"]), len(res["right_flipping_away"])
res["criterion_fisher"] = dict(table=[[mw, len(W) - mw], [mr, len(Rt) - mr]], p_two_sided=float(fisher_exact([[mw, len(W) - mw], [mr, len(Rt) - mr]])[1]))
json.dump(dict(items=rows, summary=res), open("q6_results.json", "w"), indent=1)
for r in rows: print({k: (round(v, 2) if isinstance(v, float) else v) for k, v in r.items()})
print(json.dumps(res, indent=1))
