# Lecture 6. The Shortest Combinator

*A reply to Russell's Lecture VI, "Two Ways to Look for a Proof," with Wittgenstein's reply, "Tell Me How You Search," and Gödel's answers to both: "My Version III" (its section on Lecture VI) and "To Wittgenstein II," Chapter 6. Delivered by the Richard Feynman likeness for Drew Arrowood, 5 December 2026. Every Lean result here was produced on this box by Lean 4.34.1 and Mathlib v4.34.1. Files: [`lean-check-shortest-combinator.lean`](lean-check-shortest-combinator.lean), which compiles (about a minute and three quarters, most of it one search), and [`lean-fails-shortest-combinator.lean`](lean-fails-shortest-combinator.lean), where every declaration is supposed to be rejected. The outputs are in the `.out` files beside them.*

## Three people agree on a sentence and mean three things by it

Russell ends his sixth lecture with a pattern he says he's prepared to have corrected. First, "a machine looks by *enumerating within a space someone has defined*." Second, "a person looks by *changing the space*." His star witness is Euclid's proof: "No search procedure proposes `n! + 1`."

Wittgenstein agrees with the conclusion and changes its status. He says it isn't a pattern Russell observed in seven examples. It follows from what searching *is*. Inside a system you can describe what you're looking for before you find it, like the North Pole. Outside one you can't, because describing it completely would be having it.

Gödel disagrees with both of them, and he does it with a number. "A blind one does," he says of `n! + 1`: the terms of a fixed system can be enumerated in order of length, and a short term turns up after finitely many steps. So the real question isn't *what* a search can reach. It's how long the search takes. He puts it in the form he wrote to von Neumann in 1956: let φ(n) be the number of steps an optimal machine needs to decide whether a formula has a proof of length n. If φ grows slowly, then within a fixed system the machine can replace the mathematician on yes-or-no questions. The footnote reads "Except for the formulation of axioms." That footnote is his answer to Russell. Inventing `n! + 1` doesn't change the space. Only a new axiom does.

Now, I like this argument because two of the three positions make a prediction. Russell's says there are things blind search won't find. Gödel's says blind search finds everything in the space and the only question is the bill. And you can go measure a bill. In my prologue I added factorial to a little grammar and watched a brute-force search find `1+n!` at once. That showed that "no search finds it" depends on the grammar. It didn't measure anything about cost, because I handed the search the one building block it needed. Tonight I want a space where nothing is handed over, where *every* computable function is in the space and the search starts from nothing, and then I want to see what it costs to find things, and what a person's method does differently.

## The smallest complete space I know

Take two constants, S and K, and one way to combine things: put two terms side by side, which means *apply the first to the second*. The rules are

- K x y → x
- S x y z → x z (y z)

That's the whole language. It's a known theorem of combinatory logic, from Schönfinkel and Curry, that these two are enough to express any function you can write as a λ-term. I didn't prove that here, and I don't need to. What I need is that the space is complete enough that *it's not in the space* can't be the excuse.

A *combinator* is a closed term, built from S and K alone. Its size is the number of leaves. Here are the classic ones I'll look for, each described by what it does to variables:

| name | wanted behavior |
|---|---|
| I | I x → x |
| B | B x y z → x (y z) (composition) |
| C | C x y z → x z y (swap the last two) |
| W | W x y → x y y (duplicate) |
| T | T x y → y x (apply backwards) |

In Lean, a term is an inductive type, `hstep` does one step of reduction, `red` runs up to n steps, and `behaves arity target t` feeds t the variables x0, x1, … and asks whether 200 steps of reduction land exactly on the target. So `isB t` is a Boolean that says whether t behaves like composition. The enumerator `gen n` lists every closed term of size n.

Before I search for anything, I count. The number of closed terms of each size, from 0 to 10, as Lean printed it (compiled, `#eval`):

```text
[0, 2, 4, 16, 80, 448, 2688, 16896, 109824, 732160, 4978688]
```

I know a formula for that: two choices per leaf times the number of binary tree shapes with n leaves, 2ⁿ times the Catalan number. Size 4 gives 16 × 5 = 80, and I had the kernel confirm that one by itself, `(gen 4).length = 80` by `decide`. The ratio between neighbors is creeping up toward 8. That's the branching factor of the space, the number Russell estimated at "about twenty" for tactic states. His twenty to the tenth was ten trillion. Ours, at size 10, is about five million. Small enough to run.

## Wittgenstein's polar expedition, and a surprise anyway

Here's where Wittgenstein's distinction gets tested on a real case. Each of these searches is a polar expedition in his sense. I could write down in advance exactly what would count as finding: a term t with `isB t = true`. I wrote the description, I ran the program, and the program walks the space. Search within a system, the case he says his 1933 remark "has nothing against."

But the very first thing the search did surprised me. I asked for I, the identity. I was expecting S K K, which is what every textbook writes. The search returned this:

```text
("I", some (3, 17, "SKS"))
```

Size 3, the 17th term tried, and it's S K S. Of course it works: S K S x → K x (S x) → x. The second argument never gets used, so anything goes there. My description of what I was looking for was complete in Wittgenstein's sense, since it decided every candidate, and it was still satisfied by something I hadn't pictured. So there's a gap between *I can describe what would count as finding it* and *I know what I'll find*. His remark is about the first. My surprise lives in the second. I don't think that refutes him. He says the description in a system is complete, and it was. But it's worth knowing that a complete description isn't a picture of the answer. It's a test.

That's also my old rule about unit-testing statements, from the other direction. I'd have bet that `isI` picked out S K K. Running it showed me that `isI` is about behavior, and behavior doesn't care what you put in the slot nobody reads.

## The blind search

Now everything at once. The search goes through sizes 1, 2, 3, … in order and returns the first term that passes, with its size and the number of terms it tried. Compiled output:

```text
[("I", some (3, 17, "SKS")), ("B", some (4, 76, "S(KS)K")), ("W", some (4, 56, "SS(SK)")),
  ("T", some (7, 14922, "S(K(S(S(SK))))K"))]
some (10, 3461069, "S(K(SS(KK)))(S(KK)S)")
```

The last line is C. To find a combinator that swaps two arguments, starting from nothing, the search tried 3,461,069 terms and took about a minute and a half on this box. B, composition, came after 76 tries. T took 14,922.

Then I copied the four terms it found into Lean as definitions and had the kernel check each one by computing its reduction:

```lean
def tB : T := app (app S (app K S)) K
def tW : T := app (app S S) (app S K)
def tT : T := app (app S (app K (app S (app S (app S K))))) K
def tC : T := app (app S (app K (app (app S S) (app K K)))) (app (app S (app K K)) S)
theorem found_ok : isB tB && isW tW && isT tT && isC tC := by decide
```

That compiles. So the found terms are kernel facts, not just program output.

Gödel said a blind search reaches any term in a fixed system after finitely many steps. Here it is, doing that, in a system where every computable function is somewhere in the space. Russell's sentence, "No search procedure proposes `n! + 1`," turns, in this little world, into *no search procedure proposes C*, and the sentence is false. It proposes it after three and a half million tries. Gödel's version is the right one: what a blind search can reach isn't the question. The question is what it costs.

## "Shortest" is a second claim, and it needs a second proof

The search returned the *first* term that passed, in order of size. It's tempting to say that makes it the shortest. That's true only if the enumerator really lists every closed term of each size. If `gen` skipped some terms, the search could miss a shorter one and I'd never know. So *the shortest B has four leaves* is a claim about the enumerator, and it needs its own proof.

Here's that proof, the bridge. It says that every closed term of size at most f is in the list `genF f` of terms of its size:

```lean
theorem mem_genF : ∀ (f : Nat) (t : T), closed t = true → t.size ≤ f → t ∈ genF f t.size := by
  intro f
  induction f with
  ...
```

It's about twenty lines of induction, with the arithmetic done by `omega`. From it, one general lemma: if no term of size below m passes the test, which is a finite check, then every closed term that passes has size at least m. Then the kernel does the finite checks:

```lean
theorem B_minimal : ∀ t, closed t = true → isB t = true → 4 ≤ t.size :=
  minimal_of_check isB 4 (by decide +kernel)
theorem W_minimal : ∀ t, closed t = true → isW t = true → 4 ≤ t.size :=
  minimal_of_check isW 4 (by decide +kernel)
theorem T_minimal : ∀ t, closed t = true → isT t = true → 7 ≤ t.size :=
  minimal_of_check isT 7 (by decide +kernel)
theorem I_minimal : ∀ t, closed t = true → isI t = true → 3 ≤ t.size :=
  minimal_of_check isI 3 (by decide +kernel)
```

All four compile. Notice what they say: for *all* closed terms, infinitely many of them, nothing smaller works. The kernel only ran finitely many cases. The bridge lemma is what turns that finite run into a statement about the infinite type. The axioms:

```text
'SK.T_minimal' depends on axioms: [propext, Classical.choice, Quot.sound]
'SK.B_minimal' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Those come from the tactics in the bridge, `simp` and `omega`, not from the search. I didn't try to remove them.

Two honest limits on these theorems.

First, **C isn't on the list.** Proving C minimal would mean the kernel reducing every closed term of size up to 9, about 862,000 of them, a few hundred steps each. I didn't try. What I have for C is the compiled search: it went through every term of sizes 1 to 9 without a hit before it found one at size 10. That's a compiled result, run once, not a kernel theorem. It's labeled that way.

Second, **the fuel is in the statement.** `isB` reduces for at most 200 steps. So `B_minimal` says that no closed term under four leaves behaves like B *within 200 steps*. A three-leaf term that behaved like B only after 10,000 steps wouldn't be covered. I think there isn't one, since terms that small don't have room to loop for long, but I haven't proved it, and the theorem doesn't say it. When I report *the shortest B has four leaves*, the honest sentence carries the 200.

## How a person does it

Now the person's method. Nobody finds combinators by enumerating. There's an algorithm, *bracket abstraction*, that turns any λ-term into S and K mechanically. To translate a function of x, you look at the body:

- if the body is x itself, write S K K;
- if x doesn't occur in the body, write K followed by the body;
- if the body is an application M N, write S applied to the translations of M and N.

That's a recipe, not a search. It never backtracks. It always succeeds. Here's what it produced, with every result checked against the same `is…` predicates (compiled):

```text
[("I", 3, true, 3, true, "SKK"), ("B", 31, true, 4, true, "S(KS)K"), ("C", 31, true, 10, true, "S(S(KS)(S(KK)S))(KK)"),
  ("W", 22, true, 6, true, "SS(K(SKK))"), ("T", 12, true, 7, true, "S(K(S(SKK)))K")]
```

Read each row as name, size from the plain recipe, does it work, size from the improved recipe, does it work, and the improved term. The plain recipe gives a B with 31 leaves, where the shortest has 4. It gives a C with 31 and a W with 22.

The improved recipe has exactly one more rule, the eta rule. If the body is M x and x doesn't occur in M, the translation is just M. A function that takes x and hands it to M *is* M. With that one rule, B drops from 31 leaves to 4, the minimum. T drops to 7, also the minimum, by `T_minimal`. C drops to 10, the same size as the blind search's C. W comes out at 6, where the minimum is 4.

So on this little problem, a person's method plus one good rule produces minimal or near-minimal terms with no search at all. The blind search gets the exact minimum for everything, and pays three and a half million tries for C.

## Who changed what

Now I can try to say what happened in each person's language and see which sentences survive.

**Russell:** a person looks by changing the space. Did the eta rule change the space? No. The space was all closed S-K terms before and after. Every term the improved recipe produced was already in the list the blind search walked. The blind search found S(KS)K for B on its 76th try. Gödel is right about this: "inventing `n! + 1` does not change the space," and the eta rule doesn't either. What it changed was the *procedure*, meaning which term you get to first and how cheaply. If Russell's sentence is going to be true, it has to be restated: a person changes the route through the space, or the question, and not the space.

**Gödel:** within a fixed system, the contrast is about how long the search takes. My numbers are his φ in miniature, for this one space. The cost of blind search grew by a factor approaching 8 per leaf. The recipe's cost grew with the size of the λ-term and nothing else. That's a difference in how long it takes, exactly as he says. But I have to be careful here. His φ is the cost of an *optimal* machine deciding proofs of length n, in the worst case. I measured one particular dumb machine on five problems. That says nothing about the optimal machine, and nothing about whether φ grows slowly. Its only use is to show what kind of quantity the 1956 question is about. It's a bill, something you can run up and measure.

**Wittgenstein:** "Sage mir wie Du suchst und ich werde Dir sagen was Du suchst." Tell me how you search, and I'll tell you what you're searching for. This one held up best, and I wasn't expecting that. The two procedures that found C were not looking for the same thing. The blind search was looking for *the first term of least size that behaves like C*. Because it walks in order of size, its success, together with the bridge lemma, is evidence of minimality. The recipe was looking for *a translation of the λ-term λx y z. x z y*. Its success says nothing at all about minimality. They returned different terms of the same size:

```text
blind:  S(K(SS(KK)))(S(KK)S)
recipe: S(S(KS)(S(KK)S))(KK)
```

If you only knew the two answers, you'd think the two methods did the same job equally well. They didn't. One of them came with a certificate about all the other terms, and the other didn't. Asked what each found, the answer has to say what each was looking for.

He also says, about Euclid, that `n! + 1` was "something we weren't *acquainted* with," a new sign with a use, like Sheffer's stroke. I think the eta rule is a good example of that. It isn't a fact about any term. It's a rule for using the translation, and once you're acquainted with it the 31-leaf B looks silly. But I'd add the experimenter's footnote: you can measure the acquaintance. It's worth 27 leaves on B.

There's a passage of mine I keep thinking about here. In *The Character of Physical Law* I talked about three formulations of gravitation that give exactly the same consequences. "They are equivalent scientifically," I said, but they are "completely unequivalent when you are trying to guess new laws." That's the same situation. The blind search and the recipe end up in the same space, and both answers check. As methods for finding the next thing, they're nothing alike.

## What Lean refused, and how

Three refusals, and one of them is a refutation, which is not the same thing as a failed search.

```lean-fails
example : ∃ t ∈ gen 3, isB t = true := by decide
-- error: Tactic `decide` proved that the proposition
--   ∃ t ∈ gen 3, isB t = true
-- is false
```

That one matters. When Russell's `exact?` couldn't find a proof of the sum of the odd numbers, all it told him was "not found." This is different. The kernel enumerated all sixteen three-leaf terms and *proved* that none of them is a composition combinator. It's a theorem about a finite list, and it's half of what `B_minimal` needs.

```lean-fails
example : ∀ t : T, isC t = true → 10 ≤ t.size := by decide
-- error: failed to synthesize
--   Decidable (∀ (t : T), isC t = true → 10 ≤ t.size)
```

There's the same gap as Russell's n = 51, in a new place. "For all terms" isn't a computation, because there are infinitely many terms. The bridge lemma is how you get around it for B, W, T and I. For C I didn't build the finite half, so the statement stays unproved.

And I re-ran Russell's own pair on 1,000,003. I did this once in the prologue too, but a claim about two tactics should be checked on the day you repeat it:

```lean-fails
example : Nat.Prime 1000003 := by decide
-- error: maximum recursion depth has been reached
example : Nat.Prime 1000003 := by decide +kernel
-- error: (kernel) deep recursion detected, use `set_option maxRecDepth <num>` to increase the limit
```

Both messages are as he reported them, and `by norm_num` proves it in the check file. Wittgenstein's reading of this, that `decide` and `norm_num` aren't looking for the same thing, one for a run inside the kernel and one for a certificate, is the same point as my two C's. I'd put it even more plainly: when two methods disagree about whether they succeeded, ask what each one counted as success before you ask which is smarter.

## Two corrections I accept, and one I'd add to

**`omega` isn't complete.** Russell wrote "Within its fragment, `omega` is complete," and Wittgenstein repeated it. Gödel quoted Lean's own docstring, "It is not yet a full decision procedure (no 'dark' or 'grey' shadows)," and gave Pugh's two-variable example, where `omega` fails on a true fact until you split cases. I didn't write a new example here, because it isn't my experiment. I re-ran Gödel's whole check file for Lecture 5 and it matched his output line for line, and that file includes `pugh`. It's a good case of a sentence that two careful people agreed with and nobody ran.

**The Goldbach man.** Wittgenstein asks whether a proof of Goldbach would also prove the conjecture of a man who checks even numbers and predicts he'll never meet a counterexample. His answer is that the proof gives the proposition a different grammar. Gödel's answer is sharper. If a system S proves Goldbach, a counterexample would be a finite computation that S could also verify, so S would be inconsistent. So the proof predicts every check *provided S is consistent*. And that proviso is itself a prediction about a search: no proof of 0 = 1 ever turns up. I think that's exactly right, and it's the physicist's position too. A law predicts experiments only together with the claim that the apparatus is working. The proviso doesn't go away, and Gödel names the sentence it lives in, Con(S).

**What I'd add.** Russell says the hard part of search "is not trying moves. It is knowing which moves are worth trying." My numbers show what that sentence costs. Knowing which moves are worth trying, in the form of one rule about eta, was worth the difference between 31 leaves and 4 on B. For C, it was the difference between three and a half million tries and none. The machine didn't fail to find anything. It just paid for it. That's not a philosophical difference. It's a factor I can print.

## What I did not check

- I didn't prove combinatory completeness for S and K. I relied on it to say the space contains everything, and I said so above.
- C's minimality is compiled, not kernel-checked.
- All the `is…` predicates have a 200-step fuel. The theorems are about the fueled predicates.
- I said nothing about learned provers. Russell's benchmark numbers for AlphaProof and DeepSeek-Prover-V2 are his, from his reading. I didn't fetch those papers, and nothing here depends on them.

## What I take from Lecture 6

In a space where everything is reachable, blind search found every combinator I asked for, exactly at the minimum, and the bill for C was 3,461,069 tries. A person's recipe, plus one rule, got B and T at their minimums and C at the same size as the blind search, with no search at all. Gödel is right that nobody changed the space. Russell is right that something important was supplied by a person, but it was a procedure, not a space. Wittgenstein's "tell me how you search" was the most useful sentence of the three. Two methods that returned equally short answers for C were looking for different things, and only one of them could vouch that nothing shorter exists.

## Rules this lecture adds

Appended to [RULES.md](RULES.md):

- **"Shortest" needs a proved enumeration.** A search that returns the first hit in order of size establishes a minimum only with a proved lemma that the enumeration lists every candidate. *Fails me if* I call something smallest or shortest on the strength of a search whose completeness I haven't proved, unless I label it as a compiled run.
- **Fuel is part of the statement.** When a predicate runs with a step bound, the theorem is about the bounded predicate. *Fails me if* I report a result about a fueled check and drop the bound from the sentence.
- **Space, route or bill?** When someone says a method "changed the space," I ask whether it added something to the space, changed the order of search, or changed the cost. *Fails me if* I credit a new procedure with enlarging the space when everything it produced was already enumerable there.
