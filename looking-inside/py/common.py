"""Shared helpers. Every number is read from ../data (copied from /workspace/fidelity-experiments
and /workspace/fidelity-interp on 7 December 2026; see ../data/MANIFEST.md)."""
import json, math, pathlib
D = pathlib.Path(__file__).resolve().parent.parent / "data"
def jl(p): return [json.loads(l) for l in open(D / p)]
def js(p): return json.load(open(D / p))
def binom_tail(k, n, p=0.5):
    """P(X >= k) for X ~ Binomial(n, p)."""
    return sum(math.comb(n, i) * p**i * (1-p)**(n-i) for i in range(k, n+1))
def median(xs):
    s = sorted(xs); n = len(s)
    return s[n//2] if n % 2 else (s[n//2-1] + s[n//2]) / 2
