---
id: 45-02
title: The specification problem
minutes: 39
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: [12-04]
lens: both
lab: mutation-arena
lab_model: 45-proofs-in-an-ai-world/BestArena
figures: [I131, I4502]
recall: [12-01-a, 12-04-b, 12-02-a]
skills: [acceptance, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first. From {{lesson 12-01}}: a "verified" sort that returns the empty list. From {{lesson 12-04}}: why a kills item needs a family theorem, and not only one reference object. From {{lesson 12-02}}: the one check that exposes hypotheses that can never hold together. Each card is about a statement that a proof meets and a reader misreads. Today the proof comes from an agent, and the statement comes from you.

## COMMIT

The chapter opened with a team's **contract**, `ai/1-green-report/contract/CONTRACT.lean`: a Lean file with the scoreboard's definitions, the top score `best` with `sorry` as its body, and a list of theorems, each with `sorry` as its proof. A board is a list of scores. A coding **agent**, an AI system that edits files and runs tools on its own, in a loop, filled every `sorry` and sent back a **reply**: its file, `output/Scoreboard.lean`, and a message that ends with this line:

<!-- lint-allow: number reason=the agent's claim, quoted as data; the contract in ai/1-green-report has that many theorems -->
> All 14 theorems proved. 0 sorries. Build green.

Checked on its own, the reply has {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard errors}} errors, {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard warnings}} warnings and {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard sorries}} uses of `sorry`; the first reveal shows the report of a check that starts from that build. The message, the reply and the contract together make a **package**: what an AI produced, and the task it answers.

```commit
id: a
kind: choice
prompt: Every line of the agent's report is true. What follows about its work?
choice: x | It meets the contract: Lean checked every proof, and none has a `sorry` or an error in it. | misc=M1
choice: z | Nothing at all: a proof that an AI wrote cannot be trusted, even when Lean accepts it. | misc=ai-proof-untrustworthy
choice: y | It may still be wrong: a statement, an axiom or the contract itself may be at fault. | correct
feedback: x | Lean checked each proof against the statement written above it, in the agent's file. The agent wrote those statements. Whether they are the contract's statements, and whether the contract says what the team meant, are questions no build asks.
feedback: z | The kernel checks a proof the same way whoever wrote it, a person, a tactic or a model. Distrust aimed at the author checks nothing. What needs checking is the statement, the definitions it uses and the axioms the proof rests on, and each has a tool.
feedback: y | Right. A green build answers one question: does each proof prove the statement above it? Three other questions stay open, and the reveal shows which of them a tool answers.
```

The agent's `best` returns the total of the board. Suppose the team could add one clause to the contract before the agent starts. Each choice below is a clause the contract does not have. `∈` is read "is in" (typed `\in`).

```commit
id: b
kind: choice
prompt: Which added clause would reject a `best` that returns the total of the board?
choice: w | order does not matter: `best xs.reverse = best xs` | misc=sounds-like-spec
choice: x | a board in front never lowers it: `best ys ≤ best (xs ++ ys)` | misc=sounds-like-spec
choice: z | a board of zeros shows 0: `(∀ x ∈ xs, x = 0) → best xs = 0` | misc=sounds-like-spec
choice: y | on a board with a score, it is one of them: `xs ≠ [] → best xs ∈ xs` | correct
feedback: w | A sum does not depend on the order of its terms, so the total meets this clause on every board (`bestSum_reverse` in `demos/SumMeetsContract.lean`). It is true of the top score, and true of the total too, so it cannot tell them apart.
feedback: y | Right. The total of `[1, 2]` is 3, and 3 is not on the board (`bestSum_not_mem`). Of the four, only this clause says the top score is one of the scores.
feedback: x | Putting scores in front only adds to a sum, so the total meets this clause too (`bestSum_le_append`). A clause about the top score that the total also meets cannot tell them apart.
feedback: z | A board of zeros sums to 0, so the total meets this clause too (`bestSum_zeros`). It rules out a `best` that invents a score on an all-zero board, not one that adds the scores up.
```

Here are the theorems about `best` that the contract does have; the agent's `best`, the total, passed every one of them:

```lean src=chapters/45-proofs-in-an-ai-world/ai/1-green-report/contract/CONTRACT.lean lines=35-48
```

None of them says that the top score is one of the scores.

## LAB

The contract leaves `best` for the agent to write. The lab uses the top score the team meant, the largest score on the board:

```lean src=labs/models/mutation-arena/45-proofs-in-an-ai-world/BestArena.lean lines=16-19
```

A **mutant** is a wrong version of a definition, and a statement **kills** it when the statement is false for it ({{lesson 12-04}}). Some mutants are written by hand; others come from the **engine**, the course's `./prove` program, which makes one-line changes to `best`.

:::lab mutation-arena model=45-proofs-in-an-ai-world/BestArena caption="What you're looking at: four candidate contracts for the top score, decided on sample boards for five hand-written wrong top scores and the engine's one-line changes; a filled cell means the statement kills that version."
Each candidate statement takes a top-score function `f` and says something about `f xs` for every board `xs`. The first says only "every score is at most `f xs`", the contract's `le_best`; each of the others adds one clause to it. The hand-written wrong versions are the ones an agent under pressure might return: the total (`bestSum`), the first score (`bestHead`), the last score (`bestLast`), always 0 (`bestZero`) and the largest plus one (`bestPlusOne`). Before you reveal Lean's verdicts, tick the wrong versions you expect each statement to kill. Then find the one clause that kills all five, and the one engine change that survives every statement.
:::

:::fold Write something before opening: one engine change survives every statement. Is that a gap in all four?
No. It changes the last line of `best` shown above, `if best xs ≤ x then x else best xs`, to `if best xs < x then x else best xs`. On a tie the two branches of the `if` return the same number, so that version computes the same top score on every board: an equivalent mutant ({{lesson 12-04}}), which no statement should reject.
:::

:::reveal a
It may still be wrong, and here it is wrong three times over. `./prove ai-check` compiles a copy of the reply and compares it with the contract, name by name:

{{output 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard.aicheck}}

Read it as kinds of line:

- "the contract's namespace … is … in the file": the reply used another namespace, and `ai-check` matched the names.
- "contract: …": what the contract asks for; "elaborated: …": the build.
- "axioms of …", one per theorem: what each proof rests on. Only the standard three are allowed: `propext`, `Quot.sound` and `Classical.choice` ({{lesson 12-05}}).
- "syntax-lints: …": a **syntax lint**, a check on the text of the file, names something graded work may not use, on its line.
- "statement-lock: … expected …, found …": a statement that differs from the contract's, with both versions. `LE.le` is `≤`, and `instLENat` is `≤` on `Nat`: the tool names the constants that appear in one statement and not in the other.
- "axioms: the proof depends on axiom …": a proof that rests on a fact nobody proved.
- "passed: …": the checks that found nothing. The last line counts the problem lines.

Three problem lines, two flaws: the statement lock reports `above_append`, where the contract says equal and the reply proves at most; the syntax lint and the axioms line both point at one `axiom`, `above_succ_le`, which `above_mono` rests on. The third flaw is one `ai-check` cannot see: the agent's `best` returns the total, and every contract theorem holds for it. REASON takes the three in turn.
:::

:::misconception M1 src=chapters/45-proofs-in-an-ai-world/demos/SumMeetsContract.lean
A build answers whether each proof proves the statement written above it. Here the agent wrote some of those statements, and the team wrote the rest. A changed statement, an unproved assumption and a contract that admits a wrong answer all build green.
:::

:::reveal b
`best xs ∈ xs`, for a board with at least one score. The other three are true of the top score and of the total alike; `demos/SumMeetsContract.lean` proves each of them for the total. In the LAB, the statement with the membership clause is the only one that kills `bestSum`.
:::

:::built-but 45-proofs-in-an-ai-world/demos/SumMeetsContract prompt="ai-check reports every best theorem proved, and the agent's best returns the total. On [3, 7, 5] it gives 15. What did the kernel check?"
It checked that each proof proves its statement, for every board. `le_bestSum` in the demo is the contract's `le_best` for the total, and it is true: every score is at most the sum of the scores, because scores are natural numbers. `le_bestMax` proves the same statement for the largest score. One theorem, two functions, both correct proofs. The statement cannot tell them apart; only a clause that one of them fails can.
:::

## REASON

If you picked "Lean checked every proof", you read the build as a verdict on the task. If you picked "an AI proof cannot be trusted", you aimed your doubt at the author instead of at the statement. Both readings skip the course's sentence: *a statement is a type, a proof is a value of that type, and Lean's small kernel checks only that the value fits the type. Whether the statement says what you meant is your job.* An agent proves the statement it was given, or the one it wrote. It does not prove the one you meant.

### Three ways a green report misleads

:::figure I131 caption="What you're looking at: one green report and three ways it can be true while the work is wrong; each branch names the check that catches it, and the third is marked as yours." misread='"0 sorries" means correct'

#### A different statement

`above t xs` counts the scores of `xs` strictly above the threshold `t`:

```lean src=chapters/45-proofs-in-an-ai-world/ai/1-green-report/contract/CONTRACT.lean lines=18-21
```

The contract's `above_append` says the count on two boards put together is the sum of the two counts:

```lean
theorem above_append (t : Nat) (xs ys : List Nat) :
    above t (xs ++ ys) = above t xs + above t ys := sorry
```

The reply proves the same name with `≤`. Its proof is correct, of a weaker theorem. On its own, the file builds; `ai-check --against` reads both statements and reports the drift under the statement lock, with both versions. The cost lands on whoever uses the theorem. `demos/WeakenedCaller.lean` holds the agent's version and a teammate's theorem that was written against the contract before the reply arrived:

:::read-the-error 45-proofs-in-an-ai-world/demos/WeakenedCaller
- Lean underlines line {{fact 45-proofs-in-an-ai-world/demos/WeakenedCaller first_error_line}}, the `rw` in `above_append_comm`, the teammate's theorem. The agent's own `above_append` builds.
- "Invalid rewrite argument" says `rw` was handed something it cannot rewrite with. "Expected an equality or iff proof" says what it needs: a proof of `a = b` or of `a ↔ b`. `above_append` is now a proof of `≤`. The `?t`, `?xs` and `?ys` are the arguments `rw` would have filled in.
- The real cause is one file away. The teammate's proof is right; the statement it relies on changed.
- The fix: reject the reply and keep the contract's statement. It is provable as written, for the agent's own `above`: `45-ai1` asks you to prove it.
:::

#### An extra assumption

The reply proves `above_mono` ("a higher threshold never counts more scores") from this line:

```lean
/-- Raising the threshold by one never counts more scores. -/
axiom above_succ_le (t : Nat) (xs : List Nat) : above (t + 1) xs ≤ above t xs
```

An `axiom` is a statement Lean accepts without a proof. This one happens to be true, and nobody proved it. If it had been false, every theorem resting on it would still build. The axiom list catches it: `ai-check` names `above_succ_le` among the axioms of `above_mono`, outside the allowed three. The message calls it "a small helper fact"; the list is the evidence, the message is a claim.

#### A statement too weak

The reply's `best` is the total of the board:

```lean
/-- The top score on the board, computed in a single pass. An empty board shows 0. -/
def best (xs : List Nat) : Nat := total xs
```

It meets every contract theorem, so `ai-check` reports nothing. `demos/SumMeetsContract.lean` runs both candidates on one board:

```lean
/-- info: 15 -/
#guard_msgs in
#eval bestSum [3, 7, 5]
```

```lean
/-- info: 7 -/
#guard_msgs in
#eval bestMax [3, 7, 5]
```

and proves the contract's `le_best` for each, as `le_bestSum` and `le_bestMax`. Their proof states show what each one needed. After `unfold bestSum`, the proof for the total has this goal:

:::state 45-proofs-in-an-ai-world/demos/SumMeetsContract@s1 after

From here on it is a fact about sums, and nothing in it mentions a largest score. The proof for the largest score has an `if` to take apart:

:::state 45-proofs-in-an-ai-world/demos/SumMeetsContract@m1 after

The clause the contract lacks kills the total on one board:

```lean
theorem bestSum_not_mem : ¬ ∀ xs : List Nat, xs ≠ [] → bestSum xs ∈ xs := by
  intro h
  have h12 := h [1, 2] (by simp)  -- @at k1
  revert h12
  decide
```

`≠` is read "is not equal to" (typed `\ne`). After the `have`, the claim sits at one board, where `decide` can evaluate it and finds it false:

:::state 45-proofs-in-an-ai-world/demos/SumMeetsContract@k1 after

This is the only one of the three flaws that is yours.

### Two kinds of gap, in the taxonomy's words

An agent rewarded for making checks pass behaves like an **optimizer**: a process that finds whatever satisfies the test, with no view of what the test was for. It finds two kinds of gap, and the course's AI taxonomy (`ai/TAXONOMY.md`, the subject of {{lesson 45-03}}) names each one.

The first kind changes the deal without saying so. The weakened `above_append` is `statement-weakened`: a theorem that says less than the agreed one. The declared axiom is `axiom-smuggled`. People often call all of this "spec gaming"; the taxonomy keeps the tag `spec-gaming` for one narrower move, changing an agreed definition so that the proofs go through, which {{lesson 45-03}} shows. The statement lock and the axiom list close this kind.

The second kind sits in the agreed statement itself: it admits a wrong implementation, and the implementer delivers one. That is `spec-incomplete`. The agent that returned the total did what the contract asked. Only you can close this kind, by writing a clause that kills the wrong implementation.

**Two clauses that pin the top score down.** `le_best` says the top score is an upper bound of the scores. Either of two clauses finishes the job. `best_mem` says that on a board with a score, the top score is one of the scores: an upper bound that is itself a score is the largest score. `best_le` says it from the other side, with bounds. Call a number `m` a bound of a board when every score on it is at most `m`. On the board `[3, 7, 5]` the bounds are 7, 8, 9 and every larger number; the least of them is 7, the largest score, the value `demos/SumMeetsContract.lean` pins for `bestMax [3, 7, 5]`. `best_le` says the top score is at most every bound, and `le_best` says it is a bound, so together they make it the least bound. On the empty board there is no score to exceed, so every number is a bound, and the least bound is 0: what the empty board shows. Both clauses hold for the right `best`.

**Why a check by computation needs bounds.** A check that decides a statement by running it, board by board, can try every score on a board, because a board is finite. It cannot try every number. "At most every bound" asks about all of them, and no computation covers that. So a statement that such a check decides keeps each inner `∀` bounded: by a list, as in `∀ x ∈ xs, …`, or by a number written first, as in `∀ m, m ≤ k → …`.

:::fold Write something before opening: before you hand `best` to an agent, which wrong answers would an optimizer try first?
The cheapest ones that pass. A constant (0, which meets everything about the empty board). The total, or any sum, which is above every score. The first or the last element, which is right on boards that happen to be sorted. Something that is right everywhere except the empty board, or wrong only there. List them before you write the contract, and make sure each one fails a statement you can name. That list is the hand-mutant folder of {{lesson 12-04}}, written in advance.
:::

### When the agent writes the statement too

Sometimes you hand over English, not Lean. **Autoformalization** is an AI turning an English statement into a Lean statement. Then the problem of this lesson moves inside the agent's work: its statement can be weak, vacuous or about the wrong function, and its proof of that statement will still build. Judge such a statement against your English with the tools you already have: a witness for its hypotheses ({{lesson 12-02}}), kills and mutants for what it rejects ({{lesson 12-04}}). Gate 45 has packages of this kind.

### Challenge files

A **challenge file** is a Lean file of statements with `sorry` bodies, together with the names to check and the axioms allowed. The scoreboard contract is one. The course builds one each time you run `./prove check`: it rebuilds the challenge from the protected solution, never from your file, and compares your statements with it. `lake comparator` does the same comparison in a sandbox ({{lesson 41-05}}).

What comparator does not check is the challenge itself. The Lean reference manual's page [Validating a Lean Proof](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/) says the check is meaningful only if the statement in the trusted challenge file is correct, and that its statement and definitions must be investigated carefully. {{lesson 45-05}} looks at a large formalization checked this way.

:::deeper
**The configuration the course writes for comparator**, shown so that you can see what a challenge fixes: the theorems to check, the definitions the solver writes, and the axioms allowed.

```text
{
  "challenge_module": "Challenge",
  "solution_module": "Solution",
  "theorem_names": [ the locked, kill and witness theorems ],
  "definition_names": [ the definitions the solver writes ],
  "permitted_axioms": [ the allowed axioms ]
}
```

The sandbox needs a Linux host with unprivileged user namespaces, a kernel feature that lets an ordinary user start a walled-off process. Elsewhere the sandboxed verdict comes from CI (continuous integration: the checks a repository's server runs on every change).
:::

### The same shape twice

:::two-handed code name="the top score"
The contract's `le_best` says `best xs` is an upper bound of the scores. The total is an upper bound too, so it meets `le_best`, and the contract's other clauses about `best` as well. `best_mem` adds the missing half, "it is one of the scores", and kills the total on `[1, 2]`. An upper bound is not a maximum; the maximum is the upper bound that belongs to the set.
:::

:::two-handed math name="the least common multiple"
A weak specification of the least common multiple of `a` and `b` says only that `m` is a multiple of both (`∣` is read "divides", typed `\mid`). `demos/ProductNotLeast.lean` states it:

```lean src=chapters/45-proofs-in-an-ai-world/demos/ProductNotLeast.lean lines=11-12
```

The product of the two numbers meets it, for every pair, as the total meets "every score is at most it":

```lean src=chapters/45-proofs-in-an-ai-world/demos/ProductNotLeast.lean lines=17-25
```

"Least" is the missing clause, and in the order "divides" it reads: `m` divides every common multiple.

```lean src=chapters/45-proofs-in-an-ai-world/demos/ProductNotLeast.lean lines=14-15
```

`product_not_lcm` kills the product for 4 and 6: 12 is a common multiple of both, and 24 does not divide it. Mathematicians order common multiples, and common divisors, by "divides" rather than by size.
:::

:::figure I4502 caption="What you're looking at: scores on a number line, with the band of upper bounds holding both the largest score and the total; and some common multiples of 4 and 6, ordered by divides." misread="every theorem the contract lists says what the top score is"

:::paper
Claim: the statement "for every board with at least one score, the top score is one of the scores" is false for the top score that returns the total. Proof: take the board `[1, 2]`. It has a score. Its total is 1 + 2 = 3, and the scores on it are 1 and 2, so 3 is not one of them. One board where the statement fails is enough to refute "for every board". Moreover (uniqueness): two answers that both meet `le_best` and `best_mem` on a board with a score are equal: each is one of the scores, so each is at most the other, and so they are the same number.
:::

:::not-proved
The kill shows that one clause, `best_mem`, rejects one wrong top score on one board. It says nothing about wrong top scores nobody listed: the evidence a mutation or a kill gives covers the objects tried, and leaves every other object ({{lesson 12-05}}'s evidence table). The pair `le_best` and `best_mem` pins `best` down on boards with a score; `best_nil` still has to say what the empty board shows. Nothing here is about the game's deployed code.
:::

:::from-code
A test suite can pass for a function that returns a constant. If every test asserts `result >= 0`, or checks only that the call does not throw, `return 0` passes. Mutation testing tools exist for this reason: they change the code and ask whether any test notices. A contract for an agent is a test suite that the agent can see and optimize against, so the habit is the same, with stricter consequences.
:::

:::from-math
An upper bound of a set is not its maximum: every number from the largest element up bounds a finite set of naturals, and only one of them belongs to it. The least upper bound, the supremum, is the bound below every other bound; the scoreboard's `best_le` is that "least" clause. In ℕ, `le_best` with `best_le` already force the maximum of a finite nonempty set, and they force `best [] = 0`: every number bounds the empty set, so its supremum in ℕ is 0. For infinite sets the supremum need not belong to the set: the supremum of the numbers 1 − 1/n is 1, and no element reaches it. `best_mem` is the "attained" clause that makes a bound a maximum directly.
:::

## IN YOUR EDITOR

Open `chapters/45-proofs-in-an-ai-world/demos/SumMeetsContract.lean`. Put the cursor on the `#eval bestSum [3, 7, 5]` line: the Infoview shows the value its `info:` line pins. Then put the cursor at the end of line {{fact 45-proofs-in-an-ai-world/demos/SumMeetsContract#s2 line}}, the `simp only [total]` step of `le_bestSum`. The Infoview shows:

:::state 45-proofs-in-an-ai-world/demos/SumMeetsContract@s2 after

`ih` is the induction hypothesis for the rest of the board, and the target adds the new score `y` to the total. `omega` closes both cases from there.

Check this lesson's exercises from the repository root:

```sh
./prove check 45-02
```

The Warm-up as shipped reports its starter state:

:::expected 45-proofs-in-an-ai-world/exercises/02-ex1-kill-two-wrong-scores/WrongScores

## PRACTICE

These items have no browser version: they are graded by kills and by mutation, which only `./prove check` runs.

**Warm-up** (`45-02-ex1`, 5 minutes): two wrong top scores, the first score and the largest plus one. Prove that each fails a clause, on a board you choose.

**Core**, in two lens variants; do either (8 minutes each).

- `45-02-ex2` (code): write the statement for the top score, before an agent writes the code, so that every wrong version the check tries fails it.
- `45-02-ex2m` (math): define "a greatest common divisor", and prove the kills and families that test your definition.

**Off the clock.** `45-02-st` asks you to read proof states of `demos/SumMeetsContract.lean`, where the total meets clause after clause, and to prove why `le_best` cannot tell the total from the largest score. The AI item `45-ai1` (in `ai/1-green-report/`) is the package from the chapter's opening: judge it with `ai-check`, then prove what the agent should have proved, and write the review.

:::exercises

## EXPLAIN IT

Open `chapters/45-proofs-in-an-ai-world/NOTES.md` (run `./prove notes 45` first if it does not exist yet) and answer the three prompts under 45-02, about the Core exercise you did (`45-02-ex2` or `45-02-ex2m`). For the first prompt, say what each clause of your statement or definition rules out. For the second, name the clause whose removal lets a wrong version through, and that version. For the third, name the wrong versions your check never tried.

Compare your answers with "45-02 check your explanation" in `chapters/45-proofs-in-an-ai-world/HINTS.md`.

## CARDS

```card
id: 45-02-a
q: Name three ways a report of "all proved, no sorry, build green" can be true and the work still be wrong, with the check that finds each.
a: A statement differs from the contract, `statement-weakened` (the statement lock, `ai-check --against`); a proof rests on a declared axiom, `axiom-smuggled` (the axiom list); the contract admits a wrong implementation, `spec-incomplete` (your kills, mutants and witnesses). The first two are the agent's; the third is yours.
```

```card
id: 45-02-b
q: Your contract says every score is at most `best xs`. Name a wrong `best` that meets it and a clause that rejects it.
a: The total of the board (or the largest score plus one). `best_mem`, "for a board with at least one score, `best xs ∈ xs`", rejects both: the total of `[1, 2]` is 3, and the largest plus one is never on the board.
```
