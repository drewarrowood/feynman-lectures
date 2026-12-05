#!/usr/bin/env python3
"""Check that every quotation (>= 5 words, in "..." or a > blockquote) in a lecture
appears verbatim (after normalising quotes, dashes, whitespace and markdown emphasis)
in one of the source files. Usage: check_quotes.py lecture.md [...]"""
import re, sys, glob, html
SRC = (glob.glob('/workspace/russell-essays/*.md') + glob.glob('/workspace/russell-essays/reference/*.md')
     + glob.glob('/workspace/wittgenstein-lean-reply/*.md') + glob.glob('/workspace/wittgenstein-lean-reply/*.lean')
     + glob.glob('/workspace/godel-lectures/*.md') + glob.glob('/workspace/godel-lectures/lean/*')
     + glob.glob('/workspace/feynman-lectures/sources/*.txt') + glob.glob('/workspace/feynman-lectures/sources/*.htm*')
     + glob.glob('/workspace/feynman-lectures/*.out') + glob.glob('/workspace/feynman-lectures/lean/*.out')
)
def norm(s, is_html=False):
    s = html.unescape(s)
    if is_html: s = re.sub(r'<[^>]+>', ' ', s)
    s = s.replace('\u2019', "'").replace('\u2018', "'").replace('\u201c', '"').replace('\u201d', '"')
    s = s.replace('\u2014', '-').replace('\u2013', '-').replace('--', '-').replace('\u00a0', ' ')
    s = re.sub(r'[*_`]', '', s)
    s = re.sub(r'\s+', ' ', s)
    return s.lower().strip()
corpus = {f: norm(open(f, errors='ignore').read(), f.endswith(('.htm', '.html'))) for f in SRC}
dense = [re.sub(r'[\s\'"]', '', c) for c in corpus.values()]
bad = 0
for lec in sys.argv[1:]:
    text = open(lec).read()
    text = re.sub(r'```.*?```', '', text, flags=re.S)
    quotes = re.findall(r'"([^"\n]+)"', text) + re.findall(r'\u201c([^\u201d\n]+)\u201d', text)
    bq = []; cur = []
    for line in text.split('\n'):
        if line.startswith('>'):
            cur.append(line.lstrip('> ').strip())
        elif cur:
            bq.append(' '.join(cur)); cur = []
    if cur: bq.append(' '.join(cur))
    for q in quotes + bq:
        if len(q.split()) < 5: continue
        parts = [p for p in re.split(r'\.\.\.|\u2026|\[[^\]]*\]', q) if len(p.split()) >= 3]
        miss = [p for p in parts if not any(norm(p).strip(' .,;:') in c for c in corpus.values())
                and not any(re.sub(r'[\s\'"]', '', norm(p).strip(' .,;:')) in d for d in dense)]
        if miss:
            bad += 1; print(f'MISS {lec}: {q[:160]}')
print('misses:', bad)
sys.exit(1 if bad else 0)
