"""Lecture 5: push it and see. Q1 (copying directions), Q2 (ablating single parts), Q8 (top six vs random six)."""
from collections import defaultdict
from common import js, jl, median
# Q1
q1 = js("results/Q1/q1_summary.json")
for k in ("k=1", "k=2", "k=4", "k=8"):
    c = q1[k]
    print(f"Q1 {k}: cells {c['n_cells']}, verdict flips real {c['verdict_flips_real']}, random {c['verdict_flips_random']}, "
          f"unrelated {c['verdict_flips_unrelated']}; median gap moved real {c['median_gap_moved_real']:+.3f} random {c['median_gap_moved_random']:+.3f}")
print("Q1 growth with k:", q1["growth_with_k"])
print("Q1 sanity, whole layer-19 suffix state copied (recipient: before -> after; donor):")
for s in js("results/Q1/q1_sanity.json"):
    if s["recipient"] in ("quant-swap", "quant-ok", "real-div-zero", "darapti-import"):
        print(f"   {s['recipient']:15s} {s['ld_rec']:+7.2f} -> {s['ld_full_copy']:+7.2f}  (donor {s['ld_don']:+7.2f}); one 'oracle' direction only: {s['ld_oracle_dir']:+7.2f}")
# Q2: single components, the two that flip every invalid item
rows = [r for r in jl("results/Q2/q2.jsonl") if r["arm"] == "single"]
by = defaultdict(list)
for r in rows: by[tuple(map(tuple, [r["comps"][0]]))[0]].append(r)
print("\nQ2 single-component mean ablation: components that flip at least 5 invalid items")
for comp, rs in sorted(by.items(), key=lambda kv: str(kv[0])):
    inv = [r for r in rs if r["set"] == "invalid"]; val = [r for r in rs if r["set"] == "valid"]
    fi = sum(r["flipped"] for r in inv)
    if fi >= 5:
        print(f"   {comp}: invalid flipped {fi}/{len(inv)}, mean shift {sum(r['d_ld'] for r in inv)/len(inv):+.1f}; "
              f"valid flipped {sum(r['flipped'] for r in val)}/{len(val)}, mean shift {sum(r['d_ld'] for r in val)/len(val):+.1f}")
        print(f"      invalid items' margins: clean {[r['clean_ld'] for r in inv]}")
        print(f"      invalid items' margins: after {[round(r['ld'],2) for r in inv]}")
        print(f"      valid items' margins: clean {[r['clean_ld'] for r in val]}")
        print(f"      valid items' margins: after {[round(r['ld'],2) for r in val]}")
        mi=lambda xs: sum(xs)/len(xs)
        ci,cv=mi([r['clean_ld'] for r in inv]),mi([r['clean_ld'] for r in val])
        ai,av=mi([r['ld'] for r in inv]),mi([r['ld'] for r in val])
        print(f"      class means clean: invalid {ci:+.2f}, valid {cv:+.2f}, separation {ci-cv:.2f}")
        print(f"      class means after: invalid {ai:+.2f}, valid {av:+.2f}, separation {ai-av:.2f}; items still on the FAITHFUL side: {sum(r['ld']<0 for r in inv+val)}/{len(inv+val)}")
print(f"   single components tried: {len(by)}; cells: {len(rows)}")
# Q8: the six that attribution ranks highest, against six chosen at random
q8 = js("results/Q8/q8_summary.json")
crit = js("results/Q8/q8_criterion.json")
print(f"\nQ8 held-out cells, logit effect: top six median |joint| {crit['top6|eff_ld|heldout'].get('median_abs_joint')}, random six {crit['random|eff_ld|heldout']['median_abs_joint']}")
flips = {"top6": defaultdict(lambda: [0, 0]), "random": defaultdict(lambda: [0, 0])}
for key, v in q8.items():
    if not key.startswith("primary") or "insample" in key or key.endswith("top6"): continue
    kind = "top6" if key.endswith("test_heldout") else "random"
    for item, f in v["any_flip"].items():
        cls = "U-verdict" if item in ("quant-swap", "real-div-zero") else "F-verdict"
        flips[kind][cls][0] += int(f); flips[kind][cls][1] += 1
for kind in ("top6", "random"):
    print(f"   {kind:6s} (primary arm, held out): flips " + ", ".join(f"{c} items {a}/{b}" for c, (a, b) in sorted(flips[kind].items())))
