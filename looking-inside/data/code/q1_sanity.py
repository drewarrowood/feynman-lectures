"""Q1 sanity checks (not part of Minsky's design): (i) copy the WHOLE layer-19 state at the shared suffix (V = identity);
(ii) copy only the pair's own in-sample difference direction (k=1 oracle). Confirms the patch mechanism works."""
import sys; sys.argv = ["q1"]
src = open("q1.py").read().split('out = pathlib.Path("/root/out/Q1")')[0]
exec(src)
res = []
for (u, fa) in TW:
    for rec, don in [(u, fa), (fa, u)]:
        I = torch.eye(m.model.config.hidden_size, device=DEV)
        r, S = patched(rec, don, I)
        dvec = (C[don]["h1"][PL] - C[rec]["h1"][PL]); V1 = (dvec / dvec.norm())[:, None].to(DEV)
        r1, _ = patched(rec, don, V1)
        res.append(dict(pair=f"{u}|{fa}", recipient=rec, ld_rec=C[rec]["ld"], ld_don=C[don]["ld"], ld_full_copy=r["ld"], ld_oracle_dir=r1["ld"], suffix_tokens=S,
                        full_copy_later_full_closed=dists(r, rec, don, I.cpu()[:, :1])[-1]["frac_closed_full"]))
        print(res[-1], flush=True)
json.dump(res, open("/root/out/Q1/q1_sanity.json", "w"), indent=1)
