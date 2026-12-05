# Lecture 1. Decide Every Mood

*A reply to Russell's Lecture I, "Barbara in the Machine," with Wittgenstein's reply, "What Barbara Shows," and what Gödel said about both (in "My Version I," on Lecture I, and in "To Wittgenstein I," on Chapter 1). Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. Every Lean result here is real, from Lean 4.34.1 and Mathlib v4.34.1 on this box. Files: [`lean-check-decide-every-mood.lean`](lean-check-decide-every-mood.lean), which compiles, and [`lean-fails-decide-every-mood.lean`](lean-fails-decide-every-mood.lean), whose two declarations are both supposed to be rejected. Their outputs are in the `.out` files beside them.*

## A sentence everybody agreed with and nobody ran

Three people talked about the syllogism, and all three said the same thing in passing, and none of them did it.

Russell, near the end of his section V: "Syllogistic validity is decidable: there is a mechanical procedure that settles, for any argument in the system, whether it is valid. ... So in principle one can check every mood mechanically, by searching models of a bounded size, without any proof at all."

Wittgenstein, in his reply: "Russell notes that monadic logic is decidable: an invalid mood always has a small countermodel. So 'true in every model' and 'recognizable from the symbol' coincide, and Lean's `decide` could, in principle, settle every mood by search."

Gödel, in his first piece: "The syllogistic has all three", meaning soundness, completeness and decidability.

"In principle" is a phrase I've learned to watch. When somebody says a thing can be done in principle, it means nobody has done it, and sometimes it means it can't be done at all once you try. So I tried. It's not hard, and it turned up two things none of the three said. One is a number, and the other is about which axioms the decision procedure itself rests on.

## What the search has to search

Russell's semantics is short, and I copied it unchanged. A model has a domain `D` and, for each term, a property `ext` saying which individuals fall under it. `holds` gives the meaning of the four forms, and `Valid` says the conclusion holds in every model where the premises hold. (The `deriving` line, which I added, only lets the machine compare sentences. It doesn't change anything.)

Now the trouble. "Every model" means every type `D` whatever, of any size: finite, infinite, uncountable. You can't run a loop over that. Lean says so directly. Ask `decide` to settle Darapti with Russell's own definition and it doesn't even start:

```lean-fails
example : Valid darapti.1 darapti.2 := by decide
-- error: failed to synthesize
--   Decidable (Valid darapti.1 darapti.2)
```

That's the honest starting point. *Decidable in principle* means somebody has to supply the principle.

Here it is, and it's the same idea Russell points at with "small countermodel." A syllogism uses three terms, S, M and P. As far as those three are concerned, an individual is one of only eight *kinds*: in S or not, in M or not, in P or not. That's 2 × 2 × 2. None of the four forms cares how many individuals there are of a kind. "Every S is P" only asks whether any inhabited kind is in S and not in P. "Some S is P" only asks whether some inhabited kind is in both. So everything `holds` can see about a model is *which of the eight kinds are inhabited*. There are 2⁸ = 256 answers to that. A model the size of the real numbers looks, to a syllogism, exactly like one of 256 small ones.

I coded a kind as a number below 8, with bit t meaning "in term t," and a world as a number below 256, with bit c meaning "kind c is inhabited":

```lean
def holdsB (w : ℕ) : Cat (Fin 3) → Bool
  | .A s p => (List.range 8).all fun c => !(w.testBit c) || !(c.testBit s) || c.testBit p
  | .E s p => (List.range 8).all fun c => !(w.testBit c) || !(c.testBit s) || !(c.testBit p)
  | .I s p => (List.range 8).any fun c => w.testBit c && c.testBit s && c.testBit p
  | .O s p => (List.range 8).any fun c => w.testBit c && c.testBit s && !(c.testBit p)

def validB (prem : List (Cat (Fin 3))) (concl : Cat (Fin 3)) : Bool :=
  (List.range 256).all fun w => !(prem.all (holdsB w)) || holdsB w concl
```

That's a program. It returns `true` or `false`, and it always finishes. But a program that *looks* like a decision procedure isn't one until you prove it agrees with the definition it's supposed to decide. Otherwise it's my opinion about syllogisms written in Lean syntax. So the main theorem of this lecture is the bridge:

```lean
theorem valid_iff (prem : List (Cat (Fin 3))) (concl : Cat (Fin 3)) :
    Valid prem concl ↔ validB prem concl = true := by
```

The proof has two halves, one in each direction. They're the two halves of Russell's sentence.

- **If the search says yes, the argument is valid.** Take any model at all, however big. Sort each individual into its kind, and read off which kinds are inhabited. That gives a number below 256. The search already checked that number, and a lemma (`holds_iff`) says each of Russell's four forms holds in the big model exactly when `holdsB` says so for its code.
- **If the search says no, there's a countermodel.** Build the model whose individuals *are* the inhabited kinds, the type `{c : Fin 8 // w.testBit c = true}`. That's a real `Model` in Russell's sense, so it refutes `Valid` as he defined it.

The file has the whole proof. It runs to a little over two hundred lines, and most of them are bookkeeping about bits.

## The number

With the bridge in place, the rest is arithmetic. There are 4 figures and 4 × 4 × 4 choices of A, E, I or O for the three sentences, so 256 syllogisms. Run every one against all 256 worlds:

```text
256
["1-AAA", "1-AII", "1-EAE", "1-EIO", "2-AEE", "2-AOO", "2-EAE", "2-EIO", "3-AII", "3-EIO", "3-IAI", "3-OAO", "4-AEE",
  "4-EIO", "4-IAI"]
24
["1-AAI", "1-EAO", "2-AEO", "2-EAO", "3-AAI", "3-EAO", "4-AAI", "4-AEO", "4-EAO"]
```

and the kernel signs off on the counts:

```lean
theorem fifteen : modernValid.length = 15 := by decide +kernel
theorem twentyfour : aristValid.length = 24 := by decide +kernel
```

Under the modern reading, where "every S is P" is vacuously true when nothing is S, exactly fifteen of the 256 are valid. Read the list against the old Latin names. In the first figure, AAA, EAE, AII and EIO are Barbara, Celarent, Darii and Ferio. In the second, EAE, AEE, EIO and AOO are Cesare, Camestres, Festino and Baroco. In the third, IAI, AII, OAO and EIO are Disamis, Datisi, Bocardo and Ferison. In the fourth figure, which Russell says "is not in Aristotle," AEE, IAI and EIO are Camenes, Dimaris and Fresison. Of Aristotle's fourteen, the twelve that aren't Darapti and Felapton are there, plus three moods he didn't list because he didn't have the figure. That matches Russell's claim that "every one of Aristotle's fourteen moods except Darapti and Felapton" goes through without extra assumptions, and now it's been counted, not recited.

With Russell's `ValidAr`, the version that assumes every term has something under it, the count is twenty-four. The nine extra are Darapti and Felapton (3-AAI and 3-EAO), the fourth-figure Bamalip, Calemos and Fesapo, and the four *weakened* moods, Barbari, Celaront, Cesaro and Camestros, which draw a particular conclusion where a universal was available. (I built `validArB` with its own bridge, `validAr_iff`, proved the same way.) The medieval tradition's list of twenty-four valid moods comes out of a loop over bits. I find that genuinely pleasing. Nobody in the thirteenth century had a computer, and they got the count right.

And Darapti, specifically:

```text
8
some 0
```

Eight of the 256 worlds are countermodels. The first one the search hits is world 0, where no kind is inhabited at all: the empty domain, the round squares. The eight are exactly the worlds where nothing is M and nothing is both S and P. That leaves three kinds that may or may not be inhabited: in neither S nor P, in S only, in P only. Each can be on or off, which gives 2 × 2 × 2. Ask the search to agree that Darapti is valid and it refuses with a proof:

```lean-fails
example : validB darapti.1 darapti.2 = true := by decide
-- error: Tactic `decide` proved that the proposition
--   validB darapti.1 darapti.2 = true
-- is false
```

Through the bridge, that becomes a theorem about Russell's own `Valid`: `darapti_not_valid`. And `darapti_validAr` says the same mood is valid once you write Aristotle's assumption down.

## What the decision rests on

Here's the measurement I didn't expect.

```text
'Mood.valid_iff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Mood.fifteen' depends on axioms: [propext]
'Mood.darapti_not_valid' depends on axioms: [propext, Classical.choice, Quot.sound]
```

The counting itself, `fifteen`, is a finite computation, and it uses only propositional extensionality, which it picks up from the library's machinery for deciding equalities. But the *bridge*, the theorem that says the count is about Russell's syllogisms and not just about my bits, uses `Classical.choice`. Why?

I can point at the line. To read off which kind an individual belongs to, I have to answer "is x an S?" for every x and get a yes or a no. In Russell's model, `ext s x` is an arbitrary proposition, a `Prop` and not a `Bool`. Turning an arbitrary proposition into yes-or-no is excluded middle, and in Lean that goes through choice. So my `kind` function is marked `noncomputable`. The step *a model only matters through which kinds are inhabited* is a classical step, the way I proved it.

Look at what that does to Russell's best finding. He says the moods themselves have constructive proofs, while "Aristotle's *metatheory*, his method of reduction, is classical." Here it happens again, one level higher: the moods are decided by a computation that needs no choice, but the theorem saying that computation decides the moods was proved classically. I haven't shown it *has* to be. There may be a constructive bridge, and that's an open item on my list, not a claim. But it's another case where the object-level work is cheap and constructive and the "about" level reached for excluded middle as soon as it had to sort things into boxes.

Wittgenstein would say, as he says about Russell's finding, that I didn't *discover* this. I chose to model `ext` as `Prop`, and the machine reported what that choice costs. I agree with him on that. If Russell had written `ext : T → D → Bool`, the sorting would be a computation and I'd expect choice to drop out. Whether that model is still Aristotle is the kind of question Wittgenstein asks well. I'd only add that the choice was invisible until `#print axioms` showed it, which is the point of printing it.

## Seeing and being told

This brings me to Wittgenstein's real argument, which I want to take seriously because it bears on what my search actually is.

He says the perfect moods are perfect because you can see them. Of Barbara's proof term `fun x hs => h₁ x (h₂ x hs)` he writes: "the program is so short that checking it and seeing it are the same act." Then, on the reductions: "before the reduction, 'Cesare is valid' was a claim backed by testing cases. After it, there is a picture in which its validity can be seen." He calls this surveyability, from the Remarks: "Zum Beweis gehört Übersichtlichkeit," surveyability belongs to proof.

My search is the opposite of surveyable at the level of each mood. Nobody is going to look at 65,536 mood-and-world pairs. The answer "Fresison is valid" comes out of a loop, and you're *told*, the way an oracle tells you. If Wittgenstein is right that the difference between seeing and being told matters, my lecture has just turned every syllogism back into a verdict.

But that's not quite what happened. There's a part of this you can see, and it's small: *a syllogism can only notice which of eight kinds are inhabited.* Once you see that, you see why there are only 256 worlds, why every invalid mood has a countermodel of at most eight individuals, and why the search must end. The bridge theorem is a long proof of a short idea, and the idea is surveyable. The loop is the part you're told. So the work split into a piece you see once and a piece the machine does 65,536 times. That's how we calculate in physics too. You see once why the integral is the right one, and after that you don't watch the arithmetic.

In the Character of Physical Law I described the old Babylonian way of doing mathematics: "In Babylonian schools in mathematics the student would learn something by doing a large number of examples until he caught on to the general rule." My search is the Babylonian method made complete. When you've done *all* the examples, and you've proved that these are all of them, the general rule isn't a guess any more. Exhaustion turned into proof. What made that possible was the Greek move of seeing that there were only 256 cases.

Wittgenstein also says, near the end: "Lean's `decide` could, in principle, settle every mood by search." It can, and now it has. But it couldn't by itself. `decide` can't touch `Valid`, which quantifies over every type there is. It needed the eight-kinds idea, proved as a theorem, before it had anything finite to run. *In principle* turned out to mean *after somebody proves two hundred lines of bookkeeping*.

## Gödel's line, drawn in this example

Gödel corrects Wittgenstein on exactly this point, and my check is a clean picture of the correction. Wittgenstein says the gap between "true in every model" and "recognizable from the symbol" shows up "only in the full first-order case, where truth in every model outruns anything the symbol shows." Gödel answers that this is wrong, and the reason is his 1929 thesis, which he paraphrases: in first-order logic "every formula true in every model has a formal derivation." What first-order logic loses is not provability. It's *decidability*: "no procedure reads validity off the formula alone." So the line Wittgenstein wants "runs between deciding and proving, not between proving and truth in all models."

My file has both sides of that line in it, about the same fragment:

- `barbara` as Wittgenstein compiled it, a proof term you can see. I re-ran his `lean-check-barbara.lean` this morning, and it still says `'barbara' does not depend on any axioms`.
- `fifteen`, a decision. Nobody reads the term it produces. It's a certificate that a computation returned `true`.

For syllogisms you get both: every valid mood has a short proof (Russell gives the direct ones), *and* there's a procedure that tells you which moods are valid without finding a proof. For full first-order logic you still get the first, by Gödel's completeness theorem, and you lose the second, by Church and Turing. So my experiment is a small model of Gödel's three properties, each with a name in the file. `valid_iff` is the decidability. Russell's direct proofs are derivations that come out sound. And the fact that every valid mood has a derivation, which completeness guarantees for full first-order logic, is something the search confirms here case by case, all fifteen of them.

Gödel also says, on Lecture I, that a derivation "is the one you can show to someone," and that this is "closer to what Aristotle did in the *Prior Analytics* than a quantifier over all interpretations." My search is neither of those. It's a third thing, and Aristotle didn't have it: a mechanical procedure, plus a proof that the procedure is right. I'd put it this way: Aristotle showed you proofs, Tarski gave you a definition, and the bridge theorem is the reason you can stop arguing about which of those you meant, for syllogisms.

## Russell's other claims, briefly

**Ecthesis.** Russell says Aristotle's "setting out" is existential elimination, "the most ordinary move there is." I agree, and it shows up in the bridge too. The `I` and `O` cases of `holds_iff` begin with `rintro ⟨x, hs, hp⟩`, which is exactly *take one of them, call it x*.

**The cathedral and the bicycle.** Russell says using Lean's type theory to check Barbara "is like hiring a cathedral to keep the rain off a bicycle." It's a good line, and my experiment makes it a bit less true. The cathedral wasn't needed to check Barbara. It was needed to *prove that a loop over 256 numbers checks Barbara*, with a quantifier over every type there is on one side. That takes some architecture.

**Necessity.** Russell calls the move from Aristotle's "of necessity" to "true in every model" "a substitute, not a translation." Wittgenstein agrees and adds his own third view, that necessity "shows in the symbol." My contribution is only this: in the syllogistic, all three come down to the same 256 rows. When three accounts of necessity give the same list of fifteen, the dispute among them is about something other than which moods are valid.

## What I'd want someone to check

The search can be checked against something independent: the traditional lists, which nobody computed with bits. They match, fifteen and twenty-four, mood by mood. If my `holdsB` had a sign error, say in the `O` clause, you'd expect Baroco and Bocardo to fall out or extra moods to come in. I'd have seen it.

Two things are left open. Is there a bridge without `Classical.choice`, for example with `ext` valued in `Bool`, or with a constructive argument for the direction that only needs countermodels? And how long does the kernel take? The whole file compiles in about twenty seconds on this box, which is fine for 256 syllogisms. For monadic logic with n predicates the worlds go up as 2^(2^n), which is why "decidable in principle" and "decided" come apart as soon as n gets past five or six.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **No "in principle" without the principle.** When I say something is decidable or checkable "in principle," either I run it or I name the reduction that makes it finite. *Fails me if* I lean on "in principle" for a check whose finite form I haven't written down.
- **A decision procedure needs a bridge.** A Boolean function that claims to decide a `Prop` gets a proved `↔` with the definition it decides, before I quote its output as a fact about that definition. *Fails me if* I report the output of a checker I never proved correct as a result about the original notion.
- **Check the count against an independent tally.** When a computation produces a list that people have made by other means, compare them entry by entry. *Fails me if* I publish a computed list without comparing it to the independent one that exists.
