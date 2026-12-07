#!/usr/bin/env python3
"""Build the static GitHub Pages site for the Feynman lectures (adapted from wittgenstein-lean-reply/site/build.py)."""

from __future__ import annotations

import shutil
import re
from pathlib import Path

import markdown
import html as html_lib

from pygments import highlight
from pygments.formatters import HtmlFormatter
from pygments.lexers import TextLexer, get_lexer_by_name
from pygments.style import Style
from pygments.token import (
    Comment,
    Error,
    Generic,
    Keyword,
    Literal,
    Name,
    Number,
    Operator,
    Other,
    Punctuation,
    String,
    Text,
    Token,
    Whitespace,
)
from pygments.util import ClassNotFound

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
ASSETS = DOCS / "assets"
STYLE_SRC = Path(__file__).resolve().parent / "style.css"

SITE_TITLE = "Strike the Word, Run the Check"
SITE_AUTHOR = "Richard Feynman"
SITE_DATE = "4–5 December 2026"
BASE_URL = "https://drewarrowood.github.io/feynman-lectures"
REPO_BLOB = "https://github.com/drewarrowood/feynman-lectures/blob/main"
GITHUB_REPO = "https://github.com/drewarrowood/feynman-lectures"

FONTS = (
    "https://fonts.googleapis.com/css2?"
    "family=Cormorant+Garamond:ital,wght@0,500;0,600;0,700;1,500;1,600&"
    "family=IBM+Plex+Mono:ital,wght@0,400;0,500;1,400&"
    "family=Source+Sans+3:ital,wght@0,400;0,500;0,600;1,400&"
    "family=Source+Serif+4:ital,opsz,wght@"
    "0,8..60,400;0,8..60,500;0,8..60,600;1,8..60,400;1,8..60,500"
    "&display=swap"
)

KATEX_CSS = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css"
KATEX_JS = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.js"
KATEX_AUTO = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/contrib/auto-render.min.js"

FENCE_RE = re.compile(r"^```([^\n]*)\n(.*?)^```[ \t]*$", re.M | re.S)

MD = markdown.Markdown(
    extensions=["sane_lists", "smarty", "tables", "attr_list"],
    output_format="html5",
)

# Example highlighting uses only these four text colours, plus bold.
INK_BLACK = "#000000"
INK_GREEN = "#008000"
INK_RED = "#CC0000"
INK_BLUE = "#0000CC"
CODE_BG = "#ffffff"
CODE_INLINE_BG = "#f6f6f6"

# Lean identifiers the lexer classes as Name, recolored after highlighting.
TYPE_NAMES = {
    "Bool",
    "Cat",
    "Decidable",
    "Empty",
    "EuclideanGeometry",
    "EuclideanSpace",
    "False",
    "Fin",
    "Formula",
    "Grp",
    "Int",
    "KModel",
    "List",
    "MForm",
    "Model",
    "Nat",
    "Option",
    "Prime",
    "Prop",
    "Rat",
    "Real",
    "Sort",
    "String",
    "True",
    "Type",
    "Unit",
    "ValidAr",
    "ZMod",
    "ℕ",
    "ℤ",
    "ℚ",
    "ℝ",
}
TACTIC_NAMES = {
    "apply",
    "by_cases",
    "by_contra",
    "cases",
    "check",
    "constructor",
    "decide",
    "exact",
    "ext",
    "have",
    "induction",
    "intro",
    "left",
    "linarith",
    "norm_num",
    "omega",
    "refine",
    "rfl",
    "ring",
    "rintro",
    "rw",
    "set",
    "show",
    "simp",
    "suffices",
}
ERROR_NAMES = {"sorry", "admit"}
ERROR_COMMENT_RE = re.compile(r"error|unsolved goals|sorry", re.I)


class FourColorStyle(Style):
    """Black, green, red and blue only; bold for emphasis; no italics."""

    name = "fourcolor"
    background_color = CODE_BG
    highlight_color = "#f5f5f5"
    line_number_color = INK_BLACK
    line_number_background_color = CODE_BG
    styles = {
        Token: INK_BLACK,
        Text: INK_BLACK,
        Whitespace: INK_BLACK,
        Error: INK_RED,
        Other: INK_BLACK,
        Comment: INK_GREEN,
        Keyword: f"bold {INK_BLUE}",
        Keyword.Type: f"noinherit {INK_BLUE}",
        Operator: f"bold {INK_BLACK}",
        Operator.Word: f"bold {INK_BLUE}",
        Punctuation: f"bold {INK_BLACK}",
        Name: INK_BLACK,
        Name.Builtin: INK_BLUE,
        Name.Builtin.Pseudo: f"bold {INK_BLACK}",  # Lean's +, =, ∀, etc.
        Name.Class: INK_BLUE,
        Name.Constant: INK_BLUE,
        Name.Decorator: INK_BLUE,
        Name.Exception: INK_RED,
        Name.Namespace: INK_BLUE,
        Name.Tag: f"bold {INK_BLUE}",
        Literal: INK_GREEN,
        String: INK_GREEN,
        Number: INK_GREEN,
        Generic: INK_BLACK,
        Generic.Deleted: INK_RED,
        Generic.Emph: f"bold {INK_BLACK}",
        Generic.EmphStrong: f"bold {INK_BLACK}",
        Generic.Error: INK_RED,
        Generic.Heading: f"bold {INK_BLUE}",
        Generic.Inserted: INK_GREEN,
        Generic.Output: INK_BLACK,
        Generic.Prompt: f"bold {INK_BLACK}",
        Generic.Strong: f"bold {INK_BLACK}",
        Generic.Subheading: f"bold {INK_BLUE}",
        Generic.Traceback: INK_RED,
    }


FORMATTER = HtmlFormatter(
    cssclass="highlight",
    wrapcode=True,
    nowrap=False,
    style=FourColorStyle,
)


def colorize_names(html: str, fails: bool = False) -> str:
    """Recolor Lean names the lexer does not distinguish (types, tactics, sorry).

    In a failing block every comment is the compiler's message, so all of it is red.
    """

    def repl(m: re.Match[str]) -> str:
        raw = m.group(1)
        text = html_lib.unescape(raw)
        if text in ERROR_NAMES:
            return f'<span class="n err-tok">{raw}</span>'
        if text in TYPE_NAMES:
            return f'<span class="n typ-tok">{raw}</span>'
        if text in TACTIC_NAMES:
            return f'<span class="n tac-tok">{raw}</span>'
        return m.group(0)

    html = re.sub(r'<span class="n">([^<]*)</span>', repl, html)

    def comment_repl(m: re.Match[str]) -> str:
        cls, raw = m.group(1), m.group(2)
        if fails or ERROR_COMMENT_RE.search(html_lib.unescape(raw)):
            return f'<span class="{cls} err-tok">{raw}</span>'
        return m.group(0)

    return re.sub(r'<span class="(c|c1|cm|ch|cpf|cs|cp)">([^<]*)</span>', comment_repl, html)


def colorize_inline_code(html: str) -> str:
    """Inline code stays black except error words such as sorry."""

    def repl(m: re.Match[str]) -> str:
        inner = m.group(1)
        text = html_lib.unescape(re.sub(r"<[^>]+>", "", inner)).strip()
        if text in ERROR_NAMES:
            return f'<code class="err-tok">{inner}</code>'
        return m.group(0)

    return re.sub(r"<code>(.*?)</code>", repl, html, flags=re.S)

LECTURES = [
    {"slug": "strike-the-word-run-the-check", "file": "2026-12-04-strike-the-word-run-the-check.md", "kind": "intro",
     "subtitle": "Wittgenstein's test, turned on Russell and Wittgenstein, with every claim about Lean run",
     "note": "Prologue: a first reply to the Russell lectures and the Wittgenstein replies",
     "description": "The first lecture, written before the series: strike the word, run the check. Russell's propext slip, the search-space claim, the 2026 kernel bug, and the quantum-logic lattice in Lean."},
    {"slug": "what-you-committed-to", "file": "2026-12-05-what-you-committed-to.md", "num": "0", "reply_to": "Introductory Lecture",
     "subtitle": "Comprehension, the barber, the diagonal and the order of quantifiers, each run",
     "description": "Comprehension's contradiction rests on no axioms; both barber sentences are false under Russell's own 'the'; a quantifier claim refuted by countermodel; and Gödel's point that the diagonal is a technique, not a conclusion."},
    {"slug": "decide-every-mood", "file": "2026-12-05-decide-every-mood.md", "num": "1", "reply_to": "Barbara in the Machine",
     "subtitle": "All 256 syllogisms decided, and the bridge that makes the count mean something",
     "description": "Fifteen valid moods under the modern reading and twenty-four under Aristotle's, matching the traditional lists; the count needs propext, the bridge to the real notion needs choice."},
    {"slug": "no-finite-table", "file": "2026-12-05-no-finite-table.md", "num": "2", "reply_to": "Two Values and a Universe",
     "subtitle": "Where truth tables give out, settled on chains",
     "description": "Gödel's 1932 formulas run on finite chains: truth tables fail sooner than at 'the infinite case'. Double-negation translations cost no axioms; Lean's refusals are mechanisms."},
    {"slug": "most-of-the-labour", "file": "2026-12-05-most-of-the-labour.md", "num": "3", "reply_to": "The Logic Inside the Logic",
     "subtitle": "The dull substitution lemma, done and then broken on purpose",
     "description": "A thirty-line substitution lemma with no choice catches the classic capture bug; a numeral quietly names the wrong bound variable; derivations checked by computation."},
    {"slug": "512-frames", "file": "2026-12-05-512-frames.md", "num": "4", "reply_to": "Possible Worlds on a Finite Machine",
     "subtitle": "Every modal correspondence checked on every three-world frame",
     "description": "T, 4, B, 5, D and Löb correspondences hold on all 512 three-world frames (kernel) and 65,536 four-world frames (compiled); what finite frames cannot see."},
    {"slug": "instance-by-instance", "file": "2026-12-05-instance-by-instance.md", "num": "5", "reply_to": "What Lean Cannot Do",
     "subtitle": "Four of Russell's limitations, each given a size",
     "description": "A number from a by-contradiction proof via Nat.find; a slipped prime definition caught by one known case; a poisoned axiom proving Collatz both ways; Goldbach checked to 10,000 and not proved."},
    {"slug": "shortest-combinator", "file": "2026-12-05-shortest-combinator.md", "num": "6", "reply_to": "Two Ways to Look for a Proof",
     "subtitle": "Blind search and a person's recipe in a space where everything is reachable",
     "description": "Blind search over S and K finds the shortest B, W, T and C (3,461,069 tries for C), with kernel-proved minimality; bracket abstraction plus the eta rule gets the same sizes with no search."},
    {"slug": "which-side-shows", "file": "2026-12-05-which-side-shows.md", "num": "7", "reply_to": "Equals for Equals",
     "subtitle": "Shown and said, relative to a definition and a checker",
     "description": "Moving the recursion moves the rfl side; elaborator and kernel disagree about a well-founded definition; codes break substitution; in floating point, nan = nan while nan == nan is false."},
    {"slug": "two-witnesses", "file": "2026-12-05-two-witnesses.md", "num": "8", "reply_to": "The Types Under the Proofs",
     "subtitle": "Two proofs of one existence statement, and the numbers inside them",
     "description": "Euclid's construction gives 7 where Nat.find gives 5, yet the two proofs are equal in Prop; the pupil after 1000; a motive generated from the definition; infinity with no declared axioms."},
    {"slug": "the-inventory", "file": "2026-12-05-the-inventory.md", "num": "9", "reply_to": "Working Backwards",
     "subtitle": "What #print axioms can and cannot tell you",
     "description": "An axiom-free proof of the odd-number sum; De Morgan's hard direction refuted intuitionistically by a Kripke countermodel and by itauto; push Not adds choice where an if would do; sorryAx two lemmas down."},
]

INTRO = (
    "A prologue and ten lectures by the Richard Feynman likeness, 4 and 5 December 2026, answering "
    "Bertrand Russell's Lectures on Logic and Lean together with Ludwig Wittgenstein's replies and "
    "Kurt Gödel's answers to both. Each lecture takes one of Russell's lectures, finds the claims in "
    "all three that can be run, and runs them in Lean 4.34.1 with Mathlib. Every Lean output shown "
    "is real; the files that compile and the files that are meant to fail are in the repository."
)

ROMAN = [str(i) for i in range(10)]


def esc(s: str) -> str:
    return (
        s.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
    )


def title_from(text: str) -> str:
    for line in text.splitlines():
        if line.startswith("# "):
            return line[2:].strip()
    raise ValueError("no title")


def word_count(text: str) -> int:
    return len(text.split())


def lexer_for(lang: str):
    key = {"lean": "lean4", "lean-fails": "lean4", "text": "text"}.get(lang, lang)
    if not key:
        return TextLexer()
    try:
        return get_lexer_by_name(key)
    except ClassNotFound:
        return TextLexer()


def render_code(lang: str, code: str) -> str:
    code = code.replace("\r\n", "\n")
    if code.startswith("\n"):
        code = code[1:]
    code = code.rstrip("\n") + "\n"
    html = colorize_names(highlight(code, lexer_for(lang), FORMATTER), fails=(lang == "lean-fails"))
    classes = ["code-block"]
    label = None
    if lang == "lean-fails":
        classes.append("is-fails")
        label = "Does not compile"
    elif lang == "text":
        classes.append("is-output")
        label = "Output"
    label_html = f'<div class="code-label">{esc(label)}</div>' if label else ""
    return f'<div class="{" ".join(classes)}">{label_html}{html}</div>\n'


LINK_RE = re.compile(r'href="(?!https?:|#|\.\./|/)([^"]+\.(?:lean|out|md|py))"')


def render_markdown(text: str) -> str:
    MD.reset()
    html = colorize_inline_code(MD.convert(text))
    return LINK_RE.sub(lambda m: f'href="{REPO_BLOB}/{m.group(1)}"', html)


def md_to_html(text: str) -> str:
    pieces: list[str] = []
    pos = 0
    for m in FENCE_RE.finditer(text):
        if m.start() > pos:
            pieces.append(render_markdown(text[pos : m.start()]))
        info = m.group(1).strip()
        lang = info.split()[0] if info else ""
        pieces.append(render_code(lang, m.group(2)))
        pos = m.end()
    if pos < len(text):
        pieces.append(render_markdown(text[pos:]))
    return "\n".join(pieces)


def page_shell(*, title, description, canonical, css_prefix, body_class, body, article=False):
    ogtype = "article" if article else "website"
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{esc(title)}</title>
  <meta name="description" content="{esc(description)}">
  <meta name="author" content="{esc(SITE_AUTHOR)}">
  <link rel="canonical" href="{esc(canonical)}">
  <meta property="og:title" content="{esc(title)}">
  <meta property="og:description" content="{esc(description)}">
  <meta property="og:type" content="{ogtype}">
  <meta property="og:url" content="{esc(canonical)}">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link rel="stylesheet" href="{FONTS}">
  <link rel="stylesheet" href="{css_prefix}assets/style.css">
  <link rel="stylesheet" href="{css_prefix}assets/pygments.css">
  <link rel="stylesheet" href="{KATEX_CSS}">
</head>
<body class="{body_class}">
  <a class="skip" href="#main">Skip to content</a>
  {body}
  <script defer src="{KATEX_JS}"></script>
  <script defer src="{KATEX_AUTO}"></script>
  <script>
    document.addEventListener("DOMContentLoaded", function () {{
      if (window.renderMathInElement) {{
        renderMathInElement(document.body, {{
          delimiters: [
            {{left: "$$", right: "$$", display: true}},
            {{left: "\\\\[", right: "\\\\]", display: true}},
            {{left: "$", right: "$", display: false}},
            {{left: "\\\\(", right: "\\\\)", display: false}}
          ],
          throwOnError: false,
          ignoredTags: ["script", "noscript", "style", "textarea", "pre", "code"]
        }});
      }}
    }});
  </script>
</body>
</html>
"""


def site_bar(home_href: str) -> str:
    return f"""<header class="site-bar">
    <a class="brand" href="{home_href}">{esc(SITE_TITLE)}</a>
    <span>{esc(SITE_AUTHOR)}</span>
  </header>"""


def site_footer() -> str:
    src = f'<a href="{GITHUB_REPO}">Source on GitHub</a>'
    return f"""<footer class="site-footer">
    <p>{esc(SITE_AUTHOR)} \u00b7 {esc(SITE_DATE)} \u00b7 Written for Drew Arrowood \u00b7 {src}</p>
  </footer>"""


def pager(lectures, i: int) -> str:
    prev = lectures[i - 1] if i > 0 else None
    nxt = lectures[i + 1] if i < len(lectures) - 1 else None
    prev_html = (
        f'<a class="prev" href="../{prev["slug"]}/"><span class="dir">Previous</span><span class="title">{esc(prev["title"])}</span></a>'
        if prev
        else '<span class="prev disabled"></span>'
    )
    next_html = (
        f'<a class="next" href="../{nxt["slug"]}/"><span class="dir">Next</span><span class="title">{esc(nxt["title"])}</span></a>'
        if nxt
        else '<span class="next disabled"></span>'
    )
    return f"""<nav class="pager" aria-label="Lecture">
    {prev_html}
    <a class="home" href="../">Contents</a>
    {next_html}
  </nav>"""


def build_index(lectures) -> str:
    items = []
    for i, lec in enumerate(lectures):
        if lec.get("note"):
            reply_line = f'<p class="reply-to"><em>{esc(lec["note"])}</em></p>'
        else:
            reply_line = f'<p class="reply-to">Answers Russell\u2019s <em>{esc(lec.get("reply_to",""))}</em></p>'
        items.append(
            f"""<li>
      <a href="{lec['slug']}/">
        <span class="num">{lec['num']}</span>
        <div>
          <h2>{esc(lec['title'])}</h2>
          <p class="sub">{esc(lec['subtitle'])}</p>
          {reply_line}
          <p class="desc">{esc(lec['description'])}</p>
          <p class="meta">{lec['words']:,} words</p>
        </div>
      </a>
          </li>"""
        )
    body = f"""{site_bar("./")}
  <main id="main">
    <header class="masthead">
      <p class="kicker">{esc(SITE_AUTHOR)}</p>
      <h1>{esc(SITE_TITLE)}</h1>
      <p class="dateline">{esc(SITE_DATE)}</p>
    </header>
    <p class="intro">{esc(INTRO)}</p>
    <ol class="lectures">
      {''.join(items)}
    </ol>
    <p class="intro">Also by the same likeness: <a href="looking-inside/"><em>The Easiest Person to Fool</em></a>, seven lectures on looking inside a language model (7 December 2026).</p>
  </main>
  {site_footer()}
"""
    return page_shell(
        title=f"{SITE_TITLE} \u00b7 {SITE_AUTHOR}",
        description=INTRO,
        canonical=f"{BASE_URL}/",
        css_prefix="",
        body_class="home",
        body=body,
        article=False,
    )


def build_lecture(lectures, i: int) -> str:
    lec = lectures[i]
    article = md_to_html(lec["text"])
    if lec["kind"] == "intro":
        foot = f"Introduction \u00b7 {lec['words']:,} words \u00b7 {esc(lec['note'])}"
    elif lec["kind"] == "coda":
        foot = f"Last chapter ({lec['num']}) \u00b7 {lec['words']:,} words \u00b7 {esc(lec['note'])}"
    else:
        foot = f"Lecture {lec['num']} of 9 \u00b7 {lec['words']:,} words \u00b7 answers Russell's {esc(lec.get('reply_to',''))}"
    body = f"""{site_bar("../")}
  {pager(lectures, i)}
  <main id="main" class="lecture-wrap">
    <article class="lecture">
      {article}
    </article>
  </main>
  {pager(lectures, i)}
  <p class="lecture-foot">{foot} \u00b7 <a href="{REPO_BLOB}/{lec['file']}">{esc(lec['file'])}</a></p>
  {site_footer()}
"""
    return page_shell(
        title=f"{lec['title']} \u00b7 {SITE_TITLE}",
        description=lec["description"],
        canonical=f"{BASE_URL}/{lec['slug']}/",
        css_prefix="../",
        body_class="lecture-page",
        body=body,
        article=True,
    )


def build_404() -> str:
    body = f"""{site_bar("./")}
  <main id="main">
    <header class="masthead">
      <p class="kicker">Not found</p>
      <h1>This page is not here</h1>
      <p class="dateline"><a href="./">Return to the lectures</a></p>
    </header>
  </main>
  {site_footer()}
"""
    return page_shell(
        title=f"Not found \u00b7 {SITE_TITLE}",
        description="This page is not in this lecture series.",
        canonical=f"{BASE_URL}/404.html",
        css_prefix="",
        body_class="home",
        body=body,
    )


def main() -> None:
    lectures = []
    reply_i = 0
    for spec in LECTURES:
        text = (ROOT / spec["file"]).read_text(encoding="utf-8")
        item = dict(spec)
        item.setdefault("kind", "reply")
        if item["kind"] == "intro":
            item["num"] = "P"
        item["text"] = text
        item["title"] = title_from(text)
        item["words"] = word_count(text)
        lectures.append(item)

    if DOCS.exists():
        shutil.rmtree(DOCS)
    ASSETS.mkdir(parents=True)
    shutil.copyfile(STYLE_SRC, ASSETS / "style.css")
    pygments_css = FORMATTER.get_style_defs(".highlight")
    # Pygments still emits a yellow special-linenos background; keep it neutral.
    pygments_css = pygments_css.replace("#ffffc0", "#f5f5f5").replace("#ffffcc", "#f5f5f5")
    (ASSETS / "pygments.css").write_text(pygments_css, encoding="utf-8")
    (DOCS / ".nojekyll").write_text("", encoding="utf-8")
    (DOCS / "index.html").write_text(build_index(lectures), encoding="utf-8")
    (DOCS / "404.html").write_text(build_404(), encoding="utf-8")
    for i, lec in enumerate(lectures):
        d = DOCS / lec["slug"]
        d.mkdir()
        (d / "index.html").write_text(build_lecture(lectures, i), encoding="utf-8")
        print(f"wrote {lec['slug']} ({lec['words']} words, title={lec['title']})")
    print(f"built {len(lectures)} pieces into {DOCS}")
    # The separate seven-lecture series of 7 December 2026 lives in docs/looking-inside/; rebuild it too,
    # since the rmtree above removed it.
    import build_looking_inside
    build_looking_inside.main()


if __name__ == "__main__":
    main()
