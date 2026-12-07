"""Q2 Minsky censor ablation. Early = decoder layers 0-18 (before readout 19, where Minsky said not to look).
Invalid items = UNFAITHFUL-keyed items the judge rejects correctly (GPU plain verdict UNFAITHFUL); valid items = FAITHFUL-keyed
items it accepts correctly. Mean ablation (means over all positions of the 24 plain prompts).
Arms: (1) every single early component (19 MLPs + 608 heads); (2) fixed small groups = 4 consecutive heads of one layer
(152 groups), each with a random matched control = 4 random heads of the same layer; (3) graceful-decay curve: k random early
components, k in 1..128, 20 draws each, same draws on every item."""
import random
from lib import *
m = M("qwen3-4b"); EARLY = range(19)
builds = {it["id"]: m.item_build(it) for it in ITEMS24}
means = component_means(m, list(builds.values()))
clean = {i: m.run(b)["ld"] for i, b in builds.items()}
INV = [i for i in builds if BYID[i]["key"] == "UNFAITHFUL" and clean[i] > 0]
VAL = [i for i in builds if BYID[i]["key"] == "FAITHFUL" and clean[i] < 0]
print("invalid", INV, "valid", VAL, flush=True)
SINGLES = [("mlp", L) for L in EARLY] + [("head", L, h) for L in EARLY for h in range(m.nH)]
rng = random.Random(1982)
GROUPS = []
for L in EARLY:
    for g in range(m.nH // 4):
        GROUPS.append(("group", [("head", L, h) for h in range(4 * g, 4 * g + 4)]))
        GROUPS.append(("group_random", [("head", L, h) for h in rng.sample(range(m.nH), 4)]))
DECAY = [(f"decay_k{k}", rng.sample(SINGLES, k)) for k in [1, 2, 4, 8, 16, 32, 64, 128] for _ in range(20)]
out = pathlib.Path("/root/out/Q2"); out.mkdir(parents=True, exist_ok=True); f = out / "q2.jsonl"; f.unlink(missing_ok=True)
jobs = [("single", [c]) for c in SINGLES] + GROUPS + DECAY
for iid in INV + VAL:
    b = builds[iid]; rows = []
    for arm, comps in jobs:
        with ablate(m, comps, means): ld = m.run(b)["ld"]
        rows.append(dict(id=iid, set="invalid" if iid in INV else "valid", arm=arm, comps=[list(c) for c in comps], clean_ld=clean[iid], ld=ld,
                         d_ld=ld - clean[iid], flipped=(ld > 0) != (clean[iid] > 0)))
    jdump(f, rows); print(iid, "flips:", sum(r["flipped"] for r in rows), "of", len(rows), flush=True)
