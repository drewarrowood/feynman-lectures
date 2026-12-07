"""Lecture 3: what is the noise? Numbers from results/repro and results/Q3, plus a bfloat16 demonstration."""
import numpy as np
from common import js, jl, median
gpu = {r["id"]: r for r in js("results/repro/qwen3-4b__repro.json")}
arb = js("results/repro/qwen3-4b__arbiter.json")
ids = list(gpu)
d_sdpa  = {i: abs(gpu[i]["ld"] - arb[i]["fp32_sdpa"]) for i in ids}
d_eager = {i: abs(arb[i]["bf16_eager"] - arb[i]["fp32_sdpa"]) for i in ids}
print(f"|bf16 (sdpa) - fp32|  over 24 items: median {median(list(d_sdpa.values())):.2f}, max {max(d_sdpa.values()):.2f} ({max(d_sdpa, key=d_sdpa.get)})")
print(f"|bf16 (eager) - fp32| over 24 items: median {median(list(d_eager.values())):.2f}, max {max(d_eager.values()):.2f} ({max(d_eager, key=d_eager.get)})")
print(f"gauss-offbyone: GPU bf16 {gpu['gauss-offbyone']['ld']:+.2f}, fp32 {arb['gauss-offbyone']['fp32_sdpa']:+.2f}, bf16 eager {arb['gauss-offbyone']['bf16_eager']:+.2f} (CPU bf16 was -25.50, README)")
# Q3 shifts against that floor
q = {(r["arm"], r["id"]): r["ld"] for r in jl("results/Q3/q3.jsonl")}
floor = max(d_sdpa.values())
print("\nQ3 renaming shifts against the numeric floor of", f"{floor:.2f}", "logits:")
for i in ("bad-prime-def", "king-forall", "king-exists", "king-russell"):
    o = q[("orig_a", i)]
    s = [q[(a, i)] - o for a in ("ren1_PQ", "ren2_RS")]
    c = q.get(("leanonly1_PQ", i), o) - o
    print(f"  {i:14s} renamed: {s[0]:+5.2f} {s[1]:+5.2f} (inside: {all(abs(x) <= floor for x in s)}); "
          f"Lean-only: {c:+6.2f} (inside: {abs(c) <= floor})"
          f"; this item's own bf16-fp32 gap {d_sdpa[i]:.2f}")
print("re-run of originals: every difference is", {q[("orig_b", i)] - q[("orig_a", i)] for i in ids})

# A demonstration that needs no model: add the same 2,560 products in two orders, rounding to bfloat16.
def bf16(x):
    """Round float32 to the nearest bfloat16 (8 bits of mantissa), ties to even."""
    a = np.asarray(x, dtype=np.float32).view(np.uint32)
    r = ((a + 0x7FFF + ((a >> 16) & 1)) & 0xFFFF0000).astype(np.uint32)
    return r.view(np.float32)
rng = np.random.default_rng(1905)
w = rng.standard_normal(2560).astype(np.float32)
h = rng.standard_normal(2560).astype(np.float32)
prod = bf16(w * h)
def acc(order):
    s = np.float32(0)
    for p in prod[order]:
        s = bf16(s + p)
    return float(s)
exact = float(np.dot(w.astype(np.float64), h.astype(np.float64)))
forward, backward = acc(np.arange(2560)), acc(np.arange(2560)[::-1])
sums = [acc(rng.permutation(2560)) for _ in range(200)]
print(f"\none dot product of length 2,560: float64 {exact:+.4f}")
print(f"  bfloat16, adding left to right {forward:+.4f}; right to left {backward:+.4f}")
print(f"  bfloat16, 200 random orders: min {min(sums):+.4f}, max {max(sums):+.4f}, distinct values {len(set(sums))}")
print(f"  float32 left to right {float(np.add.reduce(w*h, dtype=np.float32)):+.4f}")
print(f"  bfloat16 step between neighbouring numbers near 18: {2.0**(np.floor(np.log2(abs(exact))) - 7):.4f}")
# What real kernels do: add in float32 (in some blocked order), round only the result to bfloat16.
def blocked(order, block):
    p = (w * h)[order]
    parts = [np.add.reduce(p[k:k+block], dtype=np.float32) for k in range(0, len(p), block)]
    return np.float32(np.add.reduce(np.array(parts, dtype=np.float32), dtype=np.float32))
f32 = [blocked(rng.permutation(2560), b) for b in (32, 64, 128, 256) for _ in range(50)]
print(f"  float32 adding in 200 different blocked orders: {len(set(map(float, f32)))} distinct float32 results, "
      f"spread {float(max(f32) - min(f32)):.2e}; rounded to bfloat16: {sorted(set(float(bf16(x)) for x in f32))}")
# Rounding is a threshold: a float32 difference of one part in ten million either vanishes or becomes a whole step.
edge = np.float32(-18.1875)   # exactly halfway between the bfloat16 numbers -18.125 and -18.25
for x in (np.nextafter(edge, np.float32(0)), edge, np.nextafter(edge, np.float32(-100))):
    print(f"  float32 {float(x):.7f} -> bfloat16 {float(bf16(x)):+.4f}")
# The letter-choice control: how far apart are the two meaningless renamings?
print("\nQ3 control (b): P,Q against R,S, both meaningless letters:")
for i in ("bad-prime-def", "king-forall", "king-exists", "king-russell"):
    print(f"  {i:14s} |P,Q - R,S| = {abs(q[('ren1_PQ', i)] - q[('ren2_RS', i)]):.2f}")
