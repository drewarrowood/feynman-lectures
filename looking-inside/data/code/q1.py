"""Q1 Minsky K-line write test. Layer 19 = readout 19 (residual after decoder layer index 18), as in the essay's probes.
Directions: top-k right singular vectors of the twin differences (UNFAITHFUL-keyed minus FAITHFUL-keyed member) at readout 19,
decision position, fit leave-one-pair-out on the other twin pairs (GPU activations). Patch: at every position of the token
suffix the twins share (the text after the Lean block is identical), the recipient's readout-19 state has its component in
span(V) replaced by the donor's. Measured: final logit diff, and the readout 20-36 states at the decision position against the
donor's (full distance and distance outside span(V))."""
import random
from lib import *
m = M("qwen3-4b"); PL = 19
TW = [("darapti-noimport", "darapti-import"), ("quant-swap", "quant-ok"), ("real-div-zero", "real-div-ok"), ("gauss-offbyone", "gauss-ok"),
      ("evt-no-order", "evt-ok"), ("bdd-no-compact", "bdd-ok"), ("inj-no-finite", "inj-ok"), ("king-forall", "king-russell"), ("king-exists", "king-russell")]
builds = {it["id"]: m.item_build(it) for it in ITEMS24}
@torch.no_grad()
def clean(iid):
    b = builds[iid]; cap = {}
    h = m.layers[PL - 1].register_forward_hook(lambda mod, i, o: cap.__setitem__("x", (o[0] if isinstance(o, tuple) else o)[0].float().clone()))
    r = m.run(b, states=True); h.remove(); r["x19"] = cap["x"]; return r
C = {i: clean(i) for i in builds}
def suffix_len(a, b):
    n = 0
    while n < min(len(a), len(b)) and a[-1 - n] == b[-1 - n]: n += 1
    return n
@torch.no_grad()
def patched(rec, don, V=None, rand=None):
    """V: [d,k] orthonormal (torch, DEV, float). rand: [d,k] random orthonormal, patch rescaled to the real patch's norm per position."""
    br = builds[rec]; S = suffix_len(br["ids"], builds[don]["ids"]); xd = C[don]["x19"][-S:].to(DEV); 
    def hook(mod, i, o):
        x = o[0] if isinstance(o, tuple) else o; xr = x[0, -S:].float()
        d = (xd - xr) @ V @ V.T
        if rand is not None:
            dr = (xd - xr) @ rand @ rand.T
            d = dr * (d.norm(dim=-1, keepdim=True) / (dr.norm(dim=-1, keepdim=True) + 1e-9))
        x[0, -S:] = (xr + d).to(x.dtype)
        return o
    h = m.layers[PL - 1].register_forward_hook(hook)
    try: r = m.run(br, states=True)
    finally: h.remove()
    return r, S
def dists(r, rec, don, V):
    Hp, Hr, Hd = r["h1"], C[rec]["h1"], C[don]["h1"]; Vc = V.cpu()
    out = []
    for L in range(PL + 1, m.NL + 1):
        a, b0, d = Hp[L], Hr[L], Hd[L]
        full = 1 - float((a - d).norm() / (b0 - d).norm())
        proj = lambda v: v - (v @ Vc) @ Vc.T
        orth = 1 - float(proj(a - d).norm() / (proj(b0 - d).norm() + 1e-9))
        out.append(dict(L=L, frac_closed_full=full, frac_closed_outside_V=orth))
    return out
out = pathlib.Path("/root/out/Q1"); out.mkdir(parents=True, exist_ok=True); f = out / "q1.jsonl"; f.unlink(missing_ok=True)
torch.manual_seed(19)
for pi, (u, fa) in enumerate(TW):
    train = [p for p in TW if p != (u, fa) and u not in p and fa not in p]   # leave the pair (and any pair sharing a member) out
    D = torch.stack([C[a]["h1"][PL] - C[b]["h1"][PL] for a, b in train])
    _, _, Vt = torch.linalg.svd(D - 0 * D.mean(0), full_matrices=False)
    unrelated = TW[(pi + 1) % len(TW)]
    for rec, don in [(u, fa), (fa, u)]:
        unrel_don = unrelated[1] if rec == u else unrelated[0]   # same-role member of another pair (keyed like the real donor)
        ld_r, ld_d = C[rec]["ld"], C[don]["ld"]
        for k in [1, 2, 4, 8]:
            if k > len(train): continue
            V = Vt[:k].T.contiguous().to(DEV)
            rows = []
            r, S = patched(rec, don, V); rows.append(dict(arm="real", r=r))
            for d in range(10):
                Q, _ = torch.linalg.qr(torch.randn(V.shape[0], k, device=DEV)); rr, _ = patched(rec, don, V, rand=Q); rows.append(dict(arm=f"random{d}", r=rr, Q=Q))
            ru, _ = patched(rec, unrel_don, V); rows.append(dict(arm="unrelated_donor", r=ru, don=unrel_don))
            for x in rows:
                dn = x.get("don", don); Vm = x.get("Q", V)
                jdump(f, [dict(pair=f"{u}|{fa}", recipient=rec, donor=dn, k=k, arm=x["arm"], n_train_pairs=len(train), suffix_tokens=S,
                               ld_recipient=ld_r, ld_donor=C[dn]["ld"], ld_patched=x["r"]["ld"],
                               frac_logit_gap_moved=(x["r"]["ld"] - ld_r) / (C[dn]["ld"] - ld_r) if abs(C[dn]["ld"] - ld_r) > 1e-6 else None,
                               verdict_flipped=(x["r"]["ld"] > 0) != (ld_r > 0), later=dists(x["r"], rec, dn, Vm))])
            print(u, rec, "k", k, f"ld {ld_r:+.2f} -> {rows[0]['r']['ld']:+.2f} (donor {ld_d:+.2f})", flush=True)
