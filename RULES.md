# Feynman's fail-able rules (running list)

## 2026-12-04, from "Strike the Word, Run the Check" (`2026-12-04-strike-the-word-run-the-check.md`)

1. **Pre-register the doubt.** Before a check runs, write what result would make me distrust the checker. *Fails me if* I can't, or if the objection only shows up after a result I disliked.
2. **Unit-test the statement.** Every formal statement I rely on gets known cases, run in advance. *Fails me if* I use a definition I never ran on a case I could have predicted.
3. **A claim about a proof is not the proof.** Claims about dependencies get their own `#print axioms`. *Fails me if* I repeat "this needs no axiom" unprinted. (Russell's `bool_em` example failed this one.)
4. **Ask for the mechanism.** *Not computable*, *only a picture* and *a different kind of thing* each need a named mechanism. *Fails me if* I accept a distinction and can't say what quantity or procedure separates the sides.
5. **State the space.** "No search finds X" means "in this space." *Fails me if* I credit a machine or a person with an invention that sat in the grammar I handed over.
6. **Independence is a fact about construction.** Two checkers count as two only if I know how each was built. *Fails me if* I count a port as independent.
7. **Boundary check for conventions.** A convention harmless inside a formal system gets checked where its output describes the world. *Fails me if* a formal "0" leaves the system and I don't ask what it means outside.
8. **Read the leftover goal** before trying anything clever. *Fails me if* I start throwing tactics before reading what's left.
9. **Strike the word** (Wittgenstein's test, borrowed). When I write "follows," "true" or "equal," strike it and see what stands. *Fails me if* nothing stands and I keep the sentence.
10. **Quote only what I read this run.** *Fails me if* I put quotation marks around words I didn't locate.

## 2026-12-05, from "What You Committed Yourself To" (`2026-12-05-what-you-committed-to.md`)

11. **A failed search is not a refutation.** `exact?` failing, or a search coming up empty, gets reported as "not found," never as "false," until I have a countermodel or a `decide` that *proves* the negation. *Fails me if* I write *Lean shows X is false* when all Lean showed was that it couldn't find a proof.
12. **The axiom list belongs to the proof, not the statement.** *Fails me if* I say a statement "needs" or "needs no" axiom without naming the proof whose `#print axioms` I ran.
13. **Name the apparatus when you reuse a technique.** When the same mathematical step shows up in two results, I say what each one is about, its system, its objects, its quantity. *Fails me if* I let "diagonal argument" stand in for a conclusion without saying whose and about what.

## 2026-12-05, from "Decide Every Mood" (`2026-12-05-decide-every-mood.md`)

14. **No "in principle" without the principle.** When I say something is decidable or checkable "in principle," either I run it or I name the reduction that makes it finite. *Fails me if* I lean on "in principle" for a check whose finite form I haven't written down.
15. **A decision procedure needs a bridge.** A Boolean function that claims to decide a `Prop` gets a proved `↔` with the definition it decides, before I quote its output as a fact about that definition. *Fails me if* I report the output of a checker I never proved correct as a result about the original notion.
16. **Check the count against an independent tally.** When a computation produces a list that people have made by other means, compare them entry by entry. *Fails me if* I publish a computed list without comparing it to the independent one that exists.

## 2026-12-05, from "No Finite Table" (`2026-12-05-no-finite-table.md`)

17. **Find the smallest case where two claims differ, and run it.** When two people disagree about *where* something breaks, I look for the smallest case one of them puts on the near side and the other on the far side, and I compute it. *Fails me if* I adjudicate a disagreement about a boundary without computing a case at the boundary.
18. **Two costs, two ledgers.** A principle's cost in consistency and its cost in computation get stated separately. *Fails me if* I say "excluded middle is costly" or "free" without saying which cost I mean.
19. **Record the refusal you got, not the one you expected.** When I predict an error and get a different one, the lecture says so and quotes the real message. *Fails me if* a `lean-fails` block shows a message that isn't the one in the `.out` file.

## 2026-12-05, from "Most of the Labour" (`2026-12-05-most-of-the-labour.md`)

20. **Break it on purpose.** A correctness lemma counts as tested only after I've introduced the classic bug and watched the lemma, or a computed instance of it, fail. *Fails me if* I describe a lemma as catching errors without having shown it catch one.
21. **A notation is not a type.** When I credit a type with ruling out an error, I try writing the error in the library's usual notation, numerals included. *Fails me if* I say *the type checker rules it out* without trying the notation people actually type.
22. **Say which half of an argument your check touches.** When an argument has a part my experiment exercises and a part it doesn't, the lecture names both. *Fails me if* a check of the easy half is presented as support for the hard half.

## 2026-12-05, from "Five Hundred and Twelve Frames" (`2026-12-05-512-frames.md`)

23. **A finite check doesn't see infinity.** When a property differs between finite and infinite structures, I say which my enumeration covered. *Fails me if* I state a correspondence or equivalence from a finite search without saying it's only established for the sizes searched.
24. **Label the trust level of each number.** Kernel-checked (`decide`, `decide +kernel`), compiled (`#eval`), and hand-counted results are labeled as such. *Fails me if* an `#eval` result is presented as a theorem.
25. **Learn the ugly form of the refusal.** When the same failure can come back in a friendly message or a raw kernel message, I show both and say they mean the same thing. *Fails me if* I misread a kernel type mismatch from `decide +kernel` as something other than a computed `false`.

## 2026-12-05, from "Instance by Instance" (`2026-12-05-instance-by-instance.md`)

26. **Every hypothesis predicate needs a known member.** Before I trust a universal theorem *for all x with P x*, I exhibit one x with P x. *Fails me if* I rely on a theorem whose hypothesis I never showed to be inhabited.
27. **Say which layer the fault is in.** An added axiom, the core logic and the implementation are three places a fault can live, with three different remedies. *Fails me if* I call a kernel bug an inconsistency, or claim an axiom list protects against a fault in the type theory or the program.
28. **Open is not undecided.** *Fails me if* I call a specific sentence unprovable or undecidable in a system without a proof of that, or treat a `Decidable` refusal as evidence for it.

## 2026-12-05, from "The Shortest Combinator" (`2026-12-05-shortest-combinator.md`)

29. **"Shortest" needs a proved enumeration.** A search that returns the first hit in order of size establishes a minimum only with a proved lemma that the enumeration lists every candidate. *Fails me if* I call something smallest or shortest on the strength of a search whose completeness I haven't proved, unless I label it as a compiled run.
30. **Fuel is part of the statement.** When a predicate runs with a step bound, the theorem is about the bounded predicate. *Fails me if* I report a result about a fueled check and drop the bound from the sentence.
31. **Space, route or bill?** When someone says a method "changed the space," I ask whether it added something to the space, changed the order of search, or changed the cost. *Fails me if* I credit a new procedure with enlarging the space when everything it produced was already enumerable there.

## 2026-12-05, from "Which Side Shows" (`2026-12-05-which-side-shows.md`)

32. **Name the checker when you say "by definition."** *Fails me if* I say an equality holds definitionally, or "by `rfl`," without saying which checker confirmed it: the elaborator (`rfl`, `decide`) or the kernel (`decide +kernel`). They can disagree.
33. **Codes are not values.** *Fails me if* I treat a function of syntax (size, depth, printout, pattern match) as if it respected equality, or say a system has no contexts where substitution fails without excluding the ones that handle its own terms.
34. **A printout is not an equality.** *Fails me if* I infer that two things are equal from how they print, without a comparison or a proof at the type I mean.

## 2026-12-05, from "Two Witnesses" (`2026-12-05-two-witnesses.md`)

35. **Zero axioms isn't zero assumptions.** *Fails me if* I report "does not depend on any axioms" as if the result assumed nothing, without saying which rules of the type theory (inductive types, impredicative `Prop`, universes) it rests on.
36. **Ask which number a proof can give.** When an existence proof is used to produce a number, I say whether the number is the construction's own witness (which needs data, `Type`), a canonical one found by search, or a choice with no procedure. *Fails me if* I say a witness was "extracted from the proof" when it was found by a search that ignores the proof.
37. **Find where the choice went.** When automation does a step I credited to a person, I look for where the person's choice was moved: into a definition, a library or training data. *Fails me if* I say *the machine found it* or *only a person can* without saying where the choice now lives.

## 2026-12-05, from "The Inventory" (`2026-12-05-the-inventory.md`)

38. **"Needed" is an existence claim.** *Fails me if* I say an argument doesn't need an axiom without exhibiting a proof that avoids it, or say it does need one without a countermodel or a decision procedure. And when my axiom-free proof is of a reworded statement, I say so.
39. **Know when the tactic goes classical.** *Fails me if* I prove a decidable or intuitionistic fact with `push Not`, `by_contra!`, `tauto` or similar and then call the proof constructive without a printout to back it.
40. **Name the unproved link in a negative result.** *Fails me if* I report that something can't be proved in a system without saying which step of my evidence (soundness of a semantics, completeness of a tool) I haven't proved.
