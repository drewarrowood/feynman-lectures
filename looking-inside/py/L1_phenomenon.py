"""Lecture 1: look at the outside first. Reads the GPU reproduction run (24 items)."""
import math
from common import js, binom_tail, median
rows = js("results/repro/qwen3-4b__repro.json")
n = len(rows)
right = [r for r in rows if r["verdict"] == r["key"]]
wrong = [r for r in rows if r["verdict"] != r["key"]]
nU = sum(r["key"] == "UNFAITHFUL" for r in rows)
print(f"items: {n}; judge right: {len(right)}; wrong: {len(wrong)}")
print(f"keys: UNFAITHFUL {nU}, FAITHFUL {n-nU}; 'always say UNFAITHFUL' scores {nU}/{n}")
print(f"one-sided binomial P(>= {len(right)} of {n} | coin) = {binom_tail(len(right), n):.3f}")
f = len(right)/n
print(f"fraction right {f:.3f}; FLP I-6 rule of thumb 1/(2*sqrt(N)) = {1/(2*math.sqrt(n)):.3f}")
print(f"distance of the coin (0.5) from {f:.3f}, in those units: {(f-0.5)/(1/(2*math.sqrt(n))):.2f}")
# confusion table
for k in ("FAITHFUL", "UNFAITHFUL"):
    for v in ("FAITHFUL", "UNFAITHFUL"):
        print(f"key {k:10s} said {v:10s}: {sum(r['key']==k and r['verdict']==v for r in rows)}")
print("judge says UNFAITHFUL on", sum(r["verdict"]=="UNFAITHFUL" for r in rows), "of", n)
# how sure is it when it is wrong?
print(f"median |margin| (logits) right: {median([abs(r['ld']) for r in right]):.2f}   wrong: {median([abs(r['ld']) for r in wrong]):.2f}")
print("wrong items, margin = logit(UN) - logit(FA):")
for r in sorted(wrong, key=lambda r: -abs(r["ld"])):
    print(f"  {r['id']:18s} key {r['key']:10s} said {r['verdict']:10s} margin {r['ld']:+7.2f}")
print("smallest |margin| among all 24:", min(abs(r['ld']) for r in rows))
# what a margin of +16 means as odds between the two words
for m in (1, 3, 16):
    print(f"margin {m:2d} logits -> odds {math.exp(m):,.0f} to 1 between the two verdict words")
