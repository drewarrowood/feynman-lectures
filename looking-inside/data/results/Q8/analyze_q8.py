import json, numpy as np
S = json.load(open("q8_summary.json")); out = {}
rows = []
for k, v in S.items():
    if k.endswith("top6"): continue
    arm, rank, test = k.split("|")
    kind = "random" if test.startswith("random") else "top6"
    for kk, d in v["decomposition"].items():
        iid, meas = kk.split("|")
        rows.append(dict(arm=arm, rank=rank.replace("rank=", ""), test=test, kind=kind, id=iid, meas=meas, joint=d["joint"], s=d["singles_sum"], sp=d["singles_plus_pairs"],
                         frac_s=d["frac_singles"], frac_sp=d["frac_singles_pairs"], flip6=v["any_flip"][iid]))
json.dump(rows, open("q8_table.json", "w"), indent=0)
def fmt(x): return "—" if x is None else f"{x:.2f}"
lines = ["| arm | ranked on | tested | item | measure | joint effect | singles sum | singles+pairs | frac singles | frac singles+pairs | verdict flips at 6 |", "|---|---|---|---|---|---|---|---|---|---|---|"]
for r in rows:
    if r["kind"] != "top6": continue
    lines.append(f"| {r['arm']} | {r['rank']} | {r['test'].replace('test_','')} | {r['id']} | {r['meas']} | {r['joint']:.2f} | {r['s']:.2f} | {r['sp']:.2f} | {fmt(r['frac_s'])} | {fmt(r['frac_sp'])} | {r['flip6']} |")
open("q8_table.md", "w").write("\n".join(lines))
# criterion counts: Leibniz holds on a cell if frac_sp in [0.9, 1.1]?  He wrote 'at least 90%'; we report frac_sp >= 0.9 and also |1-frac_sp| <= 0.1
for kind in ["top6", "random"]:
    for meas in ["eff_ld", "eff_probe"]:
        R = [r for r in rows if r["kind"] == kind and r["meas"] == meas and r["test"] != "test_insample"]
        big = [r for r in R if abs(r["joint"]) >= (2.0 if meas == "eff_ld" else 0.25)]
        ge90 = sum(r["frac_sp"] is not None and r["frac_sp"] >= 0.9 for r in big); within = sum(r["frac_sp"] is not None and abs(1 - r["frac_sp"]) <= 0.1 for r in big)
        lt50 = sum(r["frac_sp"] is not None and r["frac_sp"] < 0.5 for r in big)
        fs = [r["frac_s"] for r in big]; fsp = [r["frac_sp"] for r in big]
        out[f"{kind}|{meas}|heldout"] = dict(cells=len(R), cells_with_nontrivial_joint=len(big), frac_sp_ge_0_9=ge90, frac_sp_within_10pct=within, frac_sp_lt_0_5=lt50,
                                              median_frac_singles=float(np.median(fs)) if fs else None, median_frac_singles_pairs=float(np.median(fsp)) if fsp else None,
                                              median_abs_joint=float(np.median([abs(r["joint"]) for r in R])), flips_at_6=sum(r["flip6"] for r in R))
json.dump(out, open("q8_criterion.json", "w"), indent=1)
print("\n".join(lines)); print(json.dumps(out, indent=1))
