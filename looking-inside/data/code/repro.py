"""Reproducibility check: all 24 plain verdicts + full logit lens + states on GPU (bf16) vs the cached CPU run.
Also saves GPU activations (h0,h1 per layer) for later experiments."""
import sys; from lib import *
key = sys.argv[1]; out = pathlib.Path("/root/out/repro"); out.mkdir(parents=True, exist_ok=True)
m = M(key); rows = []; acts = {}
for it in ITEMS24:
    b = m.item_build(it); t = time.time(); r = m.run(b, states=True)
    L = m.lens(r["h1"]); lens_ld = (L[:, b["tB"]] - L[:, b["tA"]]).numpy()
    rows.append(dict(model=key, id=it["id"], key=it["key"], verdict="UNFAITHFUL" if r["ld"] > 0 else "FAITHFUL", ld=r["ld"],
                     top1_is_verdict=r["top1"] in (b["tA"], b["tB"]), lens_ld=lens_ld.tolist(), n_tokens=b["P0"] + 1, P1=b["P1"],
                     seconds=round(time.time() - t, 3)))
    np.savez_compressed(out / f"{key}__{it['id']}.npz", h0=r["h0"].numpy(), h1=r["h1"].numpy(), lens_ld=lens_ld, ids=np.array(b["ids"]))
    print(it["id"], rows[-1]["verdict"], f"{r['ld']:+.3f}", rows[-1]["seconds"], flush=True)
json.dump(rows, open(out / f"{key}__repro.json", "w"), indent=0)
