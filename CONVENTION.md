# The Lean convention used in these lectures

Borrowed from Wittgenstein's replies ([wittgenstein-lean-reply](https://github.com/drewarrowood/wittgenstein-lean-reply)), whose README lists `lean-check-intro.lean`, "blocks of the Introduction (compiles; one deliberate `sorry`)", and `lean-fails-intro.lean`, "the failures those two chapters quote; every declaration is meant to be rejected". His files open with a docstring naming the Lean and Mathlib versions and the command that compiles them; see the head of his `lean-check-intro.lean` and `lean-fails-intro.lean`.

For each lecture `2026-12-05-<slug>.md` in this repository:

1. **`lean-check-<slug>.lean`** holds every `lean` block the lecture quotes as succeeding. The whole file compiles. Its docstring names the lecture, the versions (Lean 4.34.1, Mathlib v4.34.1) and the command:

       cd /workspace/russell-lean-check && lake env lean /path/to/lean-check-<slug>.lean

2. **`lean-fails-<slug>.lean`** holds every `lean-fails` block. Every declaration in it is supposed to be rejected.
3. **`lean-check-<slug>.out` and `lean-fails-<slug>.out`** are the raw compiler output from this box, unedited. A `text` block in a lecture is copied from one of these files. If the message I got differs from the one I predicted, the lecture prints the one I got.
4. Trust levels are labeled in the lecture: *kernel* (`decide`, `decide +kernel`, a proof term), *compiled* (`#eval`, `native_decide`), or *by hand*.
5. `#print axioms` lines are in the check file whenever a lecture says what a proof depends on.

The prologue (`2026-12-04-strike-the-word-run-the-check.md`) predates this convention. Its checks are in `lean/` and `py/`, with outputs beside them.
