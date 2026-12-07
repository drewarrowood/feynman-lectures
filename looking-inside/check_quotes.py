"""Check that every quotation of 5+ words in the lectures appears verbatim in a source file.
Sources: sources/ (gitignored local copies of fetched pages, listed in SOURCES.md) and data/ (the experiment records).
Run: python3 check_quotes.py"""
import json, pathlib, re, sys
HERE = pathlib.Path(__file__).parent

def norm(s):
    s = s.replace("\u2014", "-").replace("\u2013", "-").replace("\u2212", "-")
    s = re.sub(r"[\u201c\u201d\u00ab\u00bb]", '"', s); s = re.sub(r"[\u2018\u2019]", "'", s)
    s = s.replace("\\", "").replace("**", "").replace("*", "").replace("`", "")
    return re.sub(r"\s+", " ", s).strip().lower()

def strings(o):
    if isinstance(o, str): yield o
    elif isinstance(o, dict):
        for v in o.values(): yield from strings(v)
    elif isinstance(o, list):
        for v in o: yield from strings(v)

corpus = []
for p in list((HERE / "sources").rglob("*")) + list((HERE / "data").rglob("*")):
    if not p.is_file() or p.suffix not in (".txt", ".md", ".py", ".json", ".jsonl", ".htm", ".lean"): continue
    t = p.read_text(errors="ignore")
    corpus.append(t)
    if p.suffix == ".jsonl":
        for line in t.splitlines():
            try: corpus.extend(strings(json.loads(line)))
            except Exception: pass
C = norm("\n".join(corpus))

bad = 0
for f in sorted(HERE.glob("2026-12-07-*.md")):
    text = f.read_text()
    text = re.sub(r"```.*?```", "", text, flags=re.S)
    bq = re.findall(r"^> (.+)$", text, flags=re.M)
    text = re.sub(r"`[^`\n]*`", "", text)
    quotes = re.findall(r'"([^"\n]+)"', text) + re.findall(r"\u201c([^\u201d\n]+)\u201d", text)
    quotes = [q for q in quotes if not q.startswith(">")] + bq
    for q in quotes:
        if len(q.split()) < 5: continue
        n = norm(q).rstrip(".,;:")
        if n not in C:
            bad += 1; print(f"{f.name}: NOT FOUND: {q[:140]}")
print(f"unmatched quotations: {bad}")
sys.exit(1 if bad else 0)
