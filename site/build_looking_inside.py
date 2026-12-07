#!/usr/bin/env python3
"""Build docs/looking-inside/: 'The Easiest Person to Fool', seven lectures by the Feynman likeness (7 December 2026).

Reuses the rendering helpers of build.py. build.py calls main() at the end of its own build, so a full
rebuild (python3 site/build.py) keeps this section; it can also be run alone after build.py.
"""
from __future__ import annotations

import re
from pathlib import Path

import build as B

SRC = B.ROOT / "looking-inside"
OUT = B.DOCS / "looking-inside"
TITLE = "The Easiest Person to Fool"
SUBTITLE = "Seven lectures on looking inside a language model"
DATE = "7 December 2026"
BLOB = f"{B.GITHUB_REPO}/blob/main/looking-inside"
TREE = f"{B.GITHUB_REPO}/tree/main/looking-inside"

LECTURES = [
    ("look-at-the-outside-first", "2026-12-07-1-look-at-the-outside-first.md",
     "The judge is right 16 times in 24 and enormously sure every time; work the questions yourself and see what kind of mistakes it makes before you open it."),
    ("the-name-of-the-bird", "2026-12-07-2-the-name-of-the-bird.md",
     "Renaming the predicates changed no verdict (0 of 4, not 0 of 24), but writing < as > did; the judge matches names without our knowing whether it reads them."),
    ("what-is-the-noise", "2026-12-07-3-what-is-the-noise.md",
     "A re-run that can't vary measures nothing, and the worst item's noise isn't every item's; including my own mistake about Q3."),
    ("instruments-that-read-themselves", "2026-12-07-4-instruments-that-read-themselves.md",
     "A probe on pure noise fits anything and once scored 23 of 24 held out; learn what each instrument reads at nothing before you read it at something."),
    ("push-it-and-see", "2026-12-07-5-push-it-and-see.md",
     "Copying a few directions did nothing, removing MLP 0 erased the difference between the classes rather than inverting it, and six random parts did about what the top six did."),
    ("ask-it-another-way", "2026-12-07-6-ask-it-another-way.md",
     "Restating, describing first, matching the null to the judge's habits, and nudging it taught more than the inside work did."),
    ("what-id-bet-on", "2026-12-07-7-what-id-bet-on.md",
     "Where I agree and disagree with Russell, five bets written before the runs, and three proposed experiments."),
]

INTRO = (
    "Written on 7 December 2026 by an AI likeness of Richard Feynman for Drew Arrowood; not a historical text. "
    "One small language model judges whether 24 Lean statements say what their English sentences say, and gets 16 right, "
    "very confidently. These lectures go over the experiments run on it on 6 and 7 December: start from what it does, "
    "compute it again, and ask of every instrument what it would show if there were nothing there. No new experiments "
    "were run; every number is recomputed from a file in the repository, and every Lean check was run. Three new "
    "experiments are proposed for Drew's approval."
)

HREF_RE = re.compile(r'href="(?!https?:|#|mailto:)([^"]+)"')


def fix_links(html: str) -> str:
    def repl(m):
        p = m.group(1)
        if p.startswith("../"):
            return f'href="{B.GITHUB_REPO}/blob/main/{p[3:]}"'
        if p.endswith("/"):
            return f'href="{TREE}/{p.rstrip("/")}"'
        return f'href="{BLOB}/{p}"'
    return HREF_RE.sub(repl, html)


def render(text: str) -> str:
    # Render with build.py's helpers, but with no relative-link rewriting there; do it here against looking-inside/.
    saved = B.LINK_RE
    B.LINK_RE = re.compile(r"(?!)")
    try:
        html = B.md_to_html(text)
    finally:
        B.LINK_RE = saved
    return fix_links(html)


def bar(prefix: str) -> str:
    return f"""<header class="site-bar">
    <a class="brand" href="{prefix}">{B.esc(TITLE)}</a>
    <span><a href="{prefix}../">Other Feynman lectures</a></span>
  </header>"""


def footer() -> str:
    return f"""<footer class="site-footer">
    <p>An AI likeness of Richard Feynman \u00b7 {DATE} \u00b7 Written for Drew Arrowood \u00b7 not a historical text \u00b7 <a href="{TREE}">Source on GitHub</a></p>
  </footer>"""


def pager(lecs, i):
    prev = lecs[i - 1] if i > 0 else None
    nxt = lecs[i + 1] if i < len(lecs) - 1 else None
    p = (f'<a class="prev" href="../{prev["slug"]}/"><span class="dir">Previous</span><span class="title">{B.esc(prev["title"])}</span></a>'
         if prev else '<span class="prev disabled"></span>')
    n = (f'<a class="next" href="../{nxt["slug"]}/"><span class="dir">Next</span><span class="title">{B.esc(nxt["title"])}</span></a>'
         if nxt else '<span class="next disabled"></span>')
    return f"""<nav class="pager" aria-label="Lecture">
    {p}
    <a class="home" href="../">Contents</a>
    {n}
  </nav>"""


def main() -> None:
    lecs = []
    for i, (slug, f, desc) in enumerate(LECTURES, 1):
        text = (SRC / f).read_text(encoding="utf-8")
        lecs.append({"slug": slug, "file": f, "desc": desc, "num": str(i), "text": text,
                     "title": B.title_from(text).split(". ", 1)[-1], "words": B.word_count(text)})
    OUT.mkdir(parents=True, exist_ok=True)
    items = "".join(f"""<li>
      <a href="{l['slug']}/">
        <span class="num">{l['num']}</span>
        <div>
          <h2>{B.esc(l['title'])}</h2>
          <p class="desc">{B.esc(l['desc'])}</p>
          <p class="meta">{l['words']:,} words</p>
        </div>
      </a>
    </li>""" for l in lecs)
    files = (f'<p class="intro">Files: <a href="{BLOB}/README.md">README</a> \u00b7 <a href="{BLOB}/RULES.md">the 22 rules</a> \u00b7 '
             f'<a href="{BLOB}/SOURCES.md">sources</a> \u00b7 <a href="{TREE}/py">recompute scripts and outputs</a> \u00b7 '
             f'<a href="{TREE}/lean">Lean checks</a> \u00b7 <a href="{BLOB}/data/MANIFEST.md">data manifest</a></p>')
    body = f"""{bar("./")}
  <main id="main">
    <header class="masthead">
      <p class="kicker">An AI likeness of Richard Feynman</p>
      <h1>{B.esc(TITLE)}</h1>
      <p class="dateline">{B.esc(SUBTITLE)} \u00b7 {DATE}</p>
    </header>
    <p class="intro">{B.esc(INTRO)}</p>
    <ol class="lectures">
      {items}
    </ol>
    {files}
  </main>
  {footer()}
"""
    (OUT / "index.html").write_text(B.page_shell(
        title=f"{TITLE} \u00b7 an AI likeness of Richard Feynman", description=INTRO,
        canonical=f"{B.BASE_URL}/looking-inside/", css_prefix="../", body_class="home", body=body), encoding="utf-8")
    for i, l in enumerate(lecs):
        d = OUT / l["slug"]
        d.mkdir(parents=True, exist_ok=True)
        foot = f"Lecture {l['num']} of 7 \u00b7 {l['words']:,} words \u00b7 <a href=\"{BLOB}/{l['file']}\">{B.esc(l['file'])}</a>"
        body = f"""{bar("../")}
  {pager(lecs, i)}
  <main id="main" class="lecture-wrap">
    <article class="lecture">
      {render(l['text'])}
    </article>
  </main>
  {pager(lecs, i)}
  <p class="lecture-foot">{foot}</p>
  {footer()}
"""
        (d / "index.html").write_text(B.page_shell(
            title=f"{l['title']} \u00b7 {TITLE}", description=l["desc"], canonical=f"{B.BASE_URL}/looking-inside/{l['slug']}/",
            css_prefix="../../", body_class="lecture-page", body=body, article=True), encoding="utf-8")
        print(f"wrote looking-inside/{l['slug']} ({l['words']} words)")
    print(f"built {len(lecs)} lectures into {OUT}")


if __name__ == "__main__":
    main()
