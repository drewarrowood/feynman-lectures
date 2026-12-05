# SOURCES for `2026-12-04-strike-the-word-run-the-check.md`

Everything below was fetched and read on 4 December 2026 (America/New_York) before it was quoted. Local copies are in `sources/` unless noted.

## Feynman texts (quoted)

| URL | Local copy | What is quoted |
|---|---|---|
| https://www.ling.upenn.edu/~kroch/courses/lx550/readings/feynman1-4.pdf (WebFetch; plain `curl` got 403) | `sources/character-of-physical-law-ch1-4.txt` | *The Character of Physical Law* (MIT Press paperback, 1967), chapter 2 "The Relation of Mathematics to Physics": the "Philosophers may try to teach you…" passage; the Babylonian/Greek passage ("even in mathematics you can start in different places", "like a bridge with lots of members, and it is over-connected…", "To decide which are the best axioms…", "we need the Babylonian method"); the gravitation example ("If I state what the forces are…"); "It always bothers me that… an infinite number of logical operations…"; "The method of guessing the equation seems to be a pretty effective way of guessing new laws." The text is OCR with broken words ("mathe matics"); I repaired spacing only. No page numbers given. |
| https://calteches.library.caltech.edu/51/2/CargoCult.htm (curl, 200) | `sources/cargo.htm`, `sources/cargo.txt` | "Cargo Cult Science", Caltech 1974 commencement address: "The first principle is that you must not fool yourself—and you are the easiest person to fool."; the Millikan paragraph ("When they got a number that was too high above Millikan's… they didn't look so hard."); "you should report everything that you think might make it invalid"; "Details that could throw doubt on your interpretation must be given, if you know them." |
| https://feynman.com/science/what-is-science/ (WebFetch) | `sources/what-is-science-feynman-dot-com.txt` | "What Is Science?", NSTA 1966, reprinted *The Physics Teacher* 7(6), 1969: "what science is, is not what the philosophers have said it is…"; Bacon "spoke of making observations, but omitted the vital factor of judgment about what to observe and what to pay attention to"; Harvey's remark about the lord-chancellor. (The physics.csbsju.edu PDF returned an empty file by curl; not used.) |

## Facts about Lean in 2026 (cited, not Feynman)

| URL | Local copy | Used for |
|---|---|---|
| https://leodemoura.github.io/blog/2026-8-1-postmortem-for-kernel-soundness-bug-14576/ | `sources/demoura-postmortem-14576.html` | Kumar's `sorry`-free "disproof" of Collatz published 25 July; reduced 28 July; "it required two distinct bugs in two implementations"; "lean4lean is affected by the kernel bug, since its handling of inductives is a port of the reference implementation." |
| https://github.com/leanprover/lean4/issues/14576 (WebFetch; curl returned empty) | none (read via WebFetch; the repro is copied verbatim to `lean/Issue14576_repro.lean`) | The bug report, its repro, and the output `'bad' does not depend on any axioms` / `'boom' does not depend on any axioms`. |
| https://leanprover-community.github.io/blog/posts/riemann-hypothesis/ | `sources/lean-fro-rh-statement.html` | Lean FRO + Mathlib Initiative joint statement of 2026-11-21: criterion 1 ("carefully vetted by experts in Lean and number theory"), criterion 3 ("The code proves the correct statement"), and "We look forward to all the activity in the mathematical community that will help explain the new ideas in this proof." |
| https://math.mit.edu/~drew/grh/index.html | `sources/sutherland-rh-verification.html` | Andrew Sutherland's verification page (updated 2026-11-27, "All checks have finished"): "It relies on those kernels and on Mathlib's definitions being what they are intended to be." Also 175,187 files / 17,374,215 lines. |

## Russell and Wittgenstein texts (quoted from the .md files, exact)

- `/workspace/russell-essays/2026-12-03-what-lean-cannot-do.md`, `…-two-values-and-a-universe.md`, `…-two-ways-to-look-for-a-proof.md`, `…-the-types-under-the-proofs.md`, `…-barbara-in-the-machine.md`, `2026-12-04-introductory-lecture.md`
- `/workspace/wittgenstein-lean-reply/2026-12-04-before-the-replies.md`, `…-one-value-too-many.md`, `…-what-the-kernel-accepts.md`, `…-tell-me-how-you-search.md`, `…-the-rule-under-the-types.md`, `…-what-the-sign-shows.md`, `…-what-stands-when-the-name-is-struck.md`, `REVIEW.md`
- Wittgenstein's own quotations (Tractatus, RFM, PI, OC) are as he prints them in his chapters; I did not re-verify them against the Nachlass and quote them only as his text. The Tractatus 6.1271 point is taken from his `REVIEW.md` list, not from the Tractatus itself.

## What I ran (all on this box, Lean 4.34.1, Mathlib v4.34.1)

Run from `/workspace/russell-lean-check` with `lake env lean <file>`. Files and raw output are in `lean/`, `py/`.

| Claim (who, where) | File | Result |
|---|---|---|
| Kernel bug "disproved" Collatz (Russell, What Lean Cannot Do §1) | `lean/Issue14576_repro.lean` / `.out` | Real (July 2026). The 4.34.1 kernel rejects the public repro: `(kernel) invalid projection w.1` |
| `bool_em` "needs no axiom at all" (Russell, Two Values §4) | `lean/BoolEM.lean` / `.out` | His proof script: `[propext]`. Plain `Or.inr rfl`/`Or.inl rfl`: no axioms |
| Bool De Morgan clean, Prop De Morgan classical (Russell §7; Wittgenstein's test) | `lean/LectureChecks.lean` | `not_and_eq`: none; `not_and_iff`: `[propext, Classical.choice, Quot.sound]`; `or_to_not_and`: none |
| `decide` fails on 1,000,003, `norm_num` succeeds (Russell, Two Ways) | `LectureChecks.lean` | `decide`: `maximum recursion depth has been reached`; `norm_num`: accepted |
| ℕ equation by `rfl`, ℝ equation not (Wittgenstein, What the Sign Shows) | `LectureChecks.lean` | ℕ accepted; ℝ `rfl`: `Type mismatch`; ℝ `norm_num`: accepted. `0 + n = n := rfl` fails, `n + 0 = n := rfl` passes |
| Reals not decidable by computation | `LectureChecks.lean` | `#eval decide ((3:ℝ)=3)` fails: depends on noncomputable `Real.decidableEq` |
| Proof irrelevance | `LectureChecks.lean` | `example (p : Prop) (a b : p) : a = b := rfl` accepted |
| Bounded check (Russell) / Euler's polynomial | `LectureChecks.lean` | `∀ n < 50, 6 ∣ …` by `decide` accepted; `n²+n+41` prime for n<40 accepted; 40²+40+41 = 1681 = 41² |
| Pupil who continues "in the same way" (Wittgenstein) | `LectureChecks.lean` | `∀ n < 1000, dbl n = pupil n` by `decide +kernel` accepted; `dbl 1000 ≠ pupil 1000` accepted; (2000, 2004) |
| `revAux` induction without `generalizing` (Russell, Types) | `LectureChecks.lean` | Unsolved goal exactly as Russell shows; `generalizing acc` version accepted |
| `no_barber`, the woman barber (Russell, Intro) | `LectureChecks.lean` | Both accepted; `no_barber` uses no axioms |
| Darapti fails in the empty model (Russell, Barbara) | `LectureChecks.lean` | Countermodel proved; with non-empty M it is a theorem; Barbara uses no axioms |
| "No search procedure proposes n! + 1" (Russell) | `py/euclid_term_search.py` / `.out` | Depth-2 grammar: without `!` 0 survivors of 302 terms; with `!` exactly `(1+n!)` of 366 |
| Euclid's theorem (Russell, Two Ways) | `LectureChecks.lean` | Compiles; axioms `[propext, Classical.choice, Quot.sound]` |
| Mathlib conventions (Russell §5) | `LectureChecks.lean`, `lean/Extra.lean` | `1/0 = 0`, `3-5 = 0` in ℕ, `2/3 = 0` in ℕ, `√(-4) = 0`, and `1/0² = 0` all accepted |
| Quantum-logic lattice not distributive | `lean/SpinHalf.lean` | `not_distributive` accepted; axioms `[propext, Classical.choice, Quot.sound]` |
| Mathlib has no ortholattice / orthomodular law / Gleason / Kochen–Specker (Russell's erratum) | `rg -il` over `.lake/packages/mathlib/Mathlib` | No hits for "orthomodular", "ortholattice", "kochen". "Gleason" hits are Gleason's projective-cover lemmas (topology) and a Haar-measure write-up by Jonathan Gleason. `Kᗮ`, `orthogonal_orthogonal`, `inf_orthogonal_eq_bot` exist. Pinned commit `d13f23b723b8…` (24 Sep 2026); Lake warns of local changes in that checkout |

## Discrepancies and doubts

1. **Russell's `bool_em` claim** ("needs no axiom at all") is true of the theorem but not of his proof script (depends on `propext`). Small erratum; the Wittgenstein test case (Boolean De Morgan) is fine.
2. **Wittgenstein's check files.** `before-the-replies.md` lists `lean-check-intro.lean`, `lean-check-coda.lean`, `lean-fails-intro.lean` and `lean-fails-coda.lean` as files in his repository. They are not in `/workspace/wittgenstein-lean-reply/`. They exist at `/workspace/lr-intro-work/lean/`. I did not re-run them.
3. **Missing from `docs/`.** `wittgenstein-lean-reply/docs/` has pages for only eight chapters; `before-the-replies` and `what-stands-when-the-name-is-struck` (the newest, 19:06–19:07) are not built there. I used the `.md` sources as canonical.
4. **Riemann library figures.** Wittgenstein flags a mismatch between his 20 November note (about 175,000 files, replay still running) and Russell's account (17 million lines, certified). Both are consistent with Sutherland's page: 175,187 files / 17,374,215 lines, all checks finished by the 27 November update. Not a real conflict any more.
5. **Not read line by line.** I read the Russell and Wittgenstein pieces closely where they bear on the claims above (all of *What Lean Cannot Do*, *Two Values*, the *Barbara* lecture, the search and induction lectures in part, the Wittgenstein introduction, chapters on Boolean, kernel, search, rules, equality and Gödel, and `REVIEW.md`). I skimmed the modal-logic and first-order-embedding lectures, *Equals for Equals* and *Working Backwards*, and Wittgenstein's chapters on the deep embedding and modality, and I do not comment on them. The Gödel replies were not read, per the brief.
6. **The 4.34.1 Lean/Mathlib checkout** (`/workspace/russell-lean-check`) has local changes to Mathlib according to Lake. I didn't investigate; none of my claims depends on them beyond the grep above.

---

# SOURCES for Lectures 0–9 (`2026-12-05-*.md`)

Written 5 December 2026 (America/New_York). Everything quoted was read in full on this box before it was quoted, and every quotation of five or more words passes `tools/check_quotes.py` (0 misses in all ten lectures and the prologue).

## Texts answered (read in full for the lecture that answers them)

| Lecture | Russell | Wittgenstein | Gödel (`/workspace/godel-lectures/`) |
|---|---|---|---|
| 0 | `2026-12-04-introductory-lecture.md` | none (`before-the-replies.md` read for what he says about it) | `my-version-the-contradiction-and-the-syllogism.md`, `against-the-vicious-circle.md` |
| 1 | `2026-12-03-barbara-in-the-machine.md` | `what-barbara-shows.md` | `my-version-the-contradiction-and-the-syllogism.md`, `to-wittgenstein-i.md` |
| 2 | `2026-12-03-two-values-and-a-universe.md` | `one-value-too-many.md` | same two |
| 3 | `2026-12-03-the-logic-inside-the-logic.md` | `logic-cannot-be-put-in-a-box.md` | `my-version-the-logic-inside-and-the-box.md`, `to-wittgenstein-i.md` |
| 4 | `2026-12-03-possible-worlds-on-a-finite-machine.md` | `only-logical-necessity.md` | same two |
| 5 | `2026-12-03-what-lean-cannot-do.md` | `what-the-kernel-accepts.md` | `my-version-limits-and-search.md`, `what-stands-without-true.md`, `to-wittgenstein-ii.md` |
| 6 | `2026-12-03-two-ways-to-look-for-a-proof.md` | `tell-me-how-you-search.md` | `my-version-limits-and-search.md`, `to-wittgenstein-ii.md` |
| 7 | `2026-12-04-equals-for-equals.md` | `what-the-sign-shows.md` | `my-version-the-types-under-the-proofs.md`, `to-wittgenstein-ii.md` |
| 8 | `2026-12-03-the-types-under-the-proofs.md` | `the-rule-under-the-types.md` | `my-version-the-types-under-the-proofs.md`, `to-wittgenstein-ii.md`, `against-the-vicious-circle.md`, `appendix-b.md` |
| 9 | `2026-12-04-working-backwards.md` | none (said so in the lecture) | `my-version-working-backwards-and-what-was-left-out.md` |

Wittgenstein's README and his `lean-check-intro.lean` / `lean-fails-intro.lean` are the source of the convention in `CONVENTION.md`.

## Feynman texts quoted in the lectures

Only the three texts listed for the prologue (*The Character of Physical Law* ch. 1–4, "Cargo Cult Science", "What Is Science?"), from the same local copies. No page numbers are given. `sources/flp-I-01.txt` (*Feynman Lectures on Physics* I-1, from feynmanlectures.caltech.edu) was fetched and is not quoted.

## Other sources

| Source | Local copy | Used in |
|---|---|---|
| OEIS A001035 (posets) and A006905 (transitive relations), oeis.org | `sources/oeis-A001035.txt`, `sources/oeis-A006905.txt` | Lecture 4: frame counts compared with published sequences |
| Mathlib `Mathlib/Tactic/ITauto.lean` docstring (lines 18–32, 703–716 of the pinned checkout) | `sources/itauto-docstring.txt` | Lecture 9: what `itauto` claims (G4ip, complete for intuitionistic propositional logic) |
| Lean core `Float` / `Float.Model` (binary64 as `UInt64` bits) in the 4.34.1 toolchain, read with `#print` and `#check` | in the `.out` files | Lecture 7 |
| `exponentiation.threshold` option (default 256), from the error message | `lean-fails-which-side-shows.out` | Lecture 7 |

## What I ran

Every lecture's checks are in `lean-check-<slug>.lean` / `lean-fails-<slug>.lean` with raw `.out` files, compiled on this box with Lean 4.34.1 and Mathlib v4.34.1 from `/workspace/russell-lean-check`. `wcheck/` holds my re-runs of Wittgenstein's `lean-check-intro`, `lean-check-barbara`, `lean-check-equality`, `lean-check-coda`, `lean-fails-intro`, `lean-fails-coda` (from `/workspace/lr-intro-work/lean/` and his repo) and Gödel's `GodelReplyCheck` (output matched his).

## Discrepancies and things not checked

1. **Lecture 6:** minimality of the size-10 C combinator is *compiled* (exhaustive `#eval` search), not kernel-proved; I, B, W and T minimality are kernel-proved. All reduction checks use 200 steps of fuel, which is part of the statement.
2. **Lecture 9:** the ∑ odd = n² comparison (my axiom-free proof vs Mathlib's three axioms) compares different statements. `tauto` proved De Morgan's hard direction using `Classical.choice`, contrary to my prediction; the lecture says so. `itauto`'s completeness is quoted from its docstring, not checked.
3. **Lecture 7:** I predicted `decide` would refuse a `Float` equality; it *disproved* it, because `Float` is kernel-computable through `Float.Model` in this toolchain. The lecture prints what happened.
4. **Lecture 8:** some checks repeat the prologue's (the pupil, `revAux`); the lecture says so and adds new ones (the generated motive, the two witnesses).
5. **Not checked:** Solovay's arithmetic completeness (Lecture 4), Gödel's self-reference beyond what is quoted (Lecture 3), soundness of the Kripke semantics (Lecture 9: the countermodel is checked, the semantics' soundness is cited), relative consistency claims about impredicativity (Lecture 2).
6. Wittgenstein wrote no reply to Russell's Introductory Lecture or to *Working Backwards*; Lectures 0 and 9 say so and don't speak for him.
