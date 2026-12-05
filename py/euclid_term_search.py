"""
Russell ("Two Ways to Look for a Proof", sec. 6): "No search procedure proposes n! + 1."
Wittgenstein ("Tell Me How You Search"): the machine searches inside a space someone has defined.
Test: give a dumb enumerator a small grammar of terms in n. Keep a term N(n) if,
for every n in 2..12, N(n) > 1 and every prime factor of N(n) exceeds n
(the "useful property" Russell says the invention has). Report survivors.
Then see what happens when the grammar lacks factorial.
"""
import itertools, math
from sympy import factorint

def fact(x): return math.factorial(x) if 0 <= x <= 40 else None

def build(use_fact, depth):
    # terms as (string, function n -> int or None)
    base = [("n", lambda n: n), ("1", lambda n: 1), ("2", lambda n: 2)]
    terms = list(base)
    seen = {tuple(f(n) for n in range(2, 13)) for _, f in terms}
    for _ in range(depth):
        new = []
        for (a, fa), (b, fb) in itertools.product(terms, repeat=2):
            for op, g in (("+", lambda x, y: x + y), ("*", lambda x, y: x * y),
                          ("-", lambda x, y: x - y),
                          ("^", lambda x, y: x ** y if 0 <= y <= 12 and abs(x) < 10**4 else None)):
                new.append((f"({a}{op}{b})", (lambda fa, fb, g: lambda n: (lambda x, y: None if x is None or y is None else g(x, y))(fa(n), fb(n)))(fa, fb, g)))
        if use_fact:
            for a, fa in terms:
                new.append((f"{a}!", (lambda fa: lambda n: (lambda x: None if x is None else fact(x))(fa(n)))(fa)))
        for s, f in new:
            sig = tuple(f(n) for n in range(2, 13))
            if None in sig or sig in seen:
                continue
            seen.add(sig); terms.append((s, f))
    return terms

def good(f):
    for n in range(2, 13):
        N = f(n)
        if N is None or N <= 1: return False
        if min(factorint(N)) <= n: return False
    return True

for use_fact in (False, True):
    ts = build(use_fact, 2)
    surv = sorted([s for s, f in ts if good(f)], key=len)
    print(f"grammar has factorial: {use_fact}; distinct terms generated: {len(ts)}; survivors: {len(surv)}")
    for s in surv[:12]: print("   ", s)
