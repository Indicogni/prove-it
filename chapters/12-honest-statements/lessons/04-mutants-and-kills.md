---
id: 12-04
title: Mutants and kills
minutes: 40
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: mutation-arena
lab_model: 12-honest-statements/InsertArena
figures: [I59]
recall: [12-01-b, 12-02-a, 12-03-a]
skills: [intent, acceptance]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards from this chapter. From {{lesson 12-01}}: how you test whether a statement says what you meant. From {{lesson 12-02}}: the one check that exposes hypotheses that can never hold together. From {{lesson 12-03}}: the paper-reading rule for a statement at a junk input. This lesson turns the first card into a method you can run, and the other two come back as the reason a statement must be tested from both sides.

## COMMIT

This lesson introduces no new tactic. It is about judging a statement by the wrong answers it rejects. The running function splits a number of seconds into whole minutes and the seconds left over:

```lean
/-- Seconds as (minutes, seconds left over): `90` becomes `(1, 30)`. -/
def toMinSec (s : Nat) : Nat × Nat := (s / 60, s % 60)
```

`Nat × Nat` is the type of pairs of natural numbers. For a pair `p`, `p.1` is its first part and `p.2` its second, so `(toMinSec s).1` is the minutes. In a goal, Lean displays `p.1` and `p.2` as `p.fst` and `p.snd`. `s / 60` rounds down and `s % 60` is the remainder ("`s` mod 60"), both from chapter 01.

```commit
id: a
kind: choice
prompt: A teammate's statement for toMinSec, which splits seconds into minutes and seconds, says `60 * (f s).1 + (f s).2 = s` for every s. Which wrong version does it still accept?
choice: x | `(0, s)`: no minutes, all seconds. | correct
choice: y | None: toMinSec satisfies it, so the statement is complete. | misc=reference-pass-is-enough
choice: z | `(s / 100, s % 100)`. | misc=any-base-reconstructs
choice: w | `(s % 60, s / 60)`. | misc=checked-one-input
feedback: x | Right. Zero minutes and `s` seconds put `s` back together for every `s`. The statement never says the leftover must be under a minute.
feedback: y | Holding for `toMinSec` is half the test. The other half is being false for wrong versions, and `(0, s)` meets the equation at every `s`: 60 times 0, plus `s`, is `s`.
feedback: z | One clause is a weak statement, but it is not an empty one. At `s = 100` this version gives one "minute" and no seconds, and 60 times 1, plus 0, is not 100. The equation rejects it there.
feedback: w | At `s = 61` the swap is invisible: both parts are 1. A statement about every `s` must hold at every `s`, though, and at `s = 90` the swap gives 30 minutes and 1 second, which do not add up to 90. One failing input rejects the version.
```

```commit
id: b
kind: choice
prompt: You run your statement against wrong versions of a function, and one of them survives. What does that tell you?
choice: x | The real function has a bug where that version changed, unless the change was only cosmetic. | misc=survivor-means-bad-code
choice: y | That version was never tested, because the statement could not be decided on it. | misc=kills-need-decide
choice: z | Your statement accepts a wrong version, unless the change computes the same function. | correct
choice: w | Nothing needs fixing, because the statement is proved for the real function. | misc=true-means-meant
feedback: x | The changed version is the wrong one, on purpose; the real function was not touched. A survivor is news about the statement, which failed to tell the wrong version from the right one.
feedback: y | A survivor was tested, and the statement held for it. A statement that cannot be evaluated is tested another way, by proving kills yourself, and this lesson shows how.
feedback: z | Right. Either the statement is too weak, so you strengthen it, or the change made no difference to any output, and no statement could reject it. The lab shows one of each.
feedback: w | Proved for the real function is the half 12-01 called "true". A statement can be true of the real function and of a wrong one at once; then it does not say what you meant.
```

## LAB

:::lab mutation-arena model=12-honest-statements/InsertArena caption="What you're looking at: four statements about inserting a value into a sorted list, and wrong versions of the insert; predict which ones each statement rejects on the sample inputs, then see what Lean decided."
The honest function is `orderedInsert x ys`, the step of the insertion sort of {{lesson 12-01}}: it puts `x` before the first element of `ys` that is at least `x` (its definition is under the lab). Each statement takes a candidate `f` and a sample input `p`, a pair of a value `p.1` and a list `p.2`. Two wrong versions were written by hand, as a teammate might; the rest the engine made by one small change each. For each statement, tick the versions you expect it to reject, then reveal Lean's verdicts. Find the one version that survives every statement, and ask whether any statement could reject it.
:::

The lab's honest function, from `demos/EquivalentInsert.lean`:

```lean
/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys
```

On a sorted list, inserting 2 into `[1, 3]` walks past 1 and stops before 3.

:::reveal a
`(0, s)`. Zero minutes and `s` seconds satisfy `60 * 0 + s = s` at every `s`, so the statement accepts a function that never counts a minute. The other two break the equation at some input. Adding the clause "the leftover is less than 60" rejects `(0, s)` too, as soon as `s` reaches a minute. Writing that statement in Lean, and letting the check try it on wrong versions, is the Core exercise.
:::

:::reveal b
The statement accepts a wrong version, or the version is not wrong. In the lab, one version survives every statement: `x ≤ y` became `x < y`. On the sorted list `[1, 2, 3]`, inserting 2 gives the pair {{fact 12-honest-statements/demos/EquivalentInsert#sortedPair eval}}: the honest insert's output, then the changed one's. On a sorted list the two always agree, and `demos/EquivalentInsert.lean` proves it as `insertLt_eq_on_sorted`. No statement about sorted lists can reject that version, and none should.
:::

## REASON

If you picked "None: toMinSec satisfies it", you ran half the test. The third row of 12-01's statement card, "rules out", is filled only by trying a wrong answer; this lesson makes that trial a routine, and a check Lean runs.

### Wrong versions, made on purpose

Fix a function, the **reference**, and a statement `spec` about any function of its type. A **mutant** is a copy of the reference with one small, realistic change. The statement **kills** the mutant when `spec` is false for it: `¬ spec mutant` holds. A mutant the statement does not kill **survives**.

:::familiar code
Mutants come from two places. **Hand mutants** are the mistakes a teammate might make, each described in one line in the teammate's voice: "reports everything as seconds". **Systematic mutants** are made by the engine, which applies a fixed list of one-line edits to the reference's code and keeps each result that still compiles: flip a comparison (`<` and `≤`, `>` and `≥`), add or subtract 1 from a number, swap the two branches of an `if`, replace one case of a `match` with another's, drop an element from a list being built, return a constant (`[]`, `0`, `none`, `false`), change `+ 1` to `- 1` or back, drop a `reverse`, or swap `max` and `min`. Hand mutants model the mistakes people make; systematic ones cover the one-line slips nobody thought to list, and nothing else.
:::

Some changes make no difference. An **equivalent mutant** computes the same output as the reference on every input the statement is about. The surviving insert in the lab is one: on a sorted list, a value equal to `x` sits next to `x` either way, so the lists come out equal. On the unsorted list `[3, 1]` the two differ, giving the pair {{fact 12-honest-statements/demos/EquivalentInsert#unsortedPair eval}}, but a statement about inserting into sorted lists says nothing about unsorted ones. A survivor therefore asks one question: is it a wrong version my statement accepts, or a version that is not wrong?

:::fold Write something before opening: a survivor appears, and you suspect it is equivalent. What would settle it, one way or the other?
An input where its output differs from the reference's, among the inputs your statement is about, settles it one way: the mutant is wrong, and your statement should reject it at that input. A proof that the outputs agree on every such input settles it the other way, as `insertLt_eq_on_sorted` does. Running more tests can only find the first; the second needs a proof.
:::

### The statement as a sieve

:::figure I59 caption="What you're looking at: four statements about the lab's insert as sieves; the reference, a hand mutant, a systematic mutant and an equivalent version pass the line or stop at it. allThree stops both wrong ones." misread="a statement that passes is a good statement"

A statement does its job when it does two things at once: it holds for the reference, and it fails for each mutant. Either half alone is cheap. `True` holds for everything, so it keeps the reference and kills nothing. `False` kills every mutant and also rejects the reference, so you can never prove it. A statement that passes only one half has not been tested; it has been agreed with. This is the vacuity idea of {{lesson 12-02}} again: there, hypotheses that hold for nothing; here, a conclusion that holds for everything.

### When Lean can decide it: `./prove mutate`

For a function on finite data, the check can run itself. The statement takes the function as its argument and quantifies over one input:

```lean
def weakSpec (f : Nat → Nat × Nat) : Prop :=
  ∀ s : Nat, 60 * (f s).1 + (f s).2 = s
```

Lean cannot try every `s`, but it can try a list of them. The engine puts each mutant in the place of `f`, takes each input from a list, and asks `decide`, which evaluates a closed statement, whether the statement holds there. One input where it is false kills the mutant. The command is

```sh
./prove mutate <file> --spec weakSpec --impl toMinSec
```

and it reports each systematic mutant, the change it made and whether the statement killed it. `./prove mutate` uses the list named `inputs` in your file; `./prove check` decides the same statement on a hidden list of its own.

:::deeper
**Reading a `./prove mutate` report.** It comes in three parts.

- A header names the file, the function it mutated, the statement and the inputs it decided it on.
- One line per systematic mutant gives the line it changed, before and after the edit, and its fate: killed by some input, survived every input, or not decided, which happens when the file has no `inputs` list or `decide` cannot evaluate the statement.
- A last line counts the three fates. Each survivor is a question for you: a wrong version your statement accepts, or an equivalent one (see "Wrong versions, made on purpose").
:::

Here is one systematic mutant from the lab, the `if` branches swapped. The reference line:

```text
| y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys
```

The mutant's line:

```text
| y :: ys => if x ≤ y then y :: orderedInsert x ys else x :: y :: ys
```

Systematic mutants are one-line slips like this one, and only that. `(0, s)` from the COMMIT is a hand mutant, a mistake a person makes: no one-line edit of `(s / 60, s % 60)` produces it. So a clean `./prove mutate` report is not a pass: it says nothing about hand mutants nobody wrote. The Core exercise has hand mutants of its own, and `./prove check` runs them.

The course grades a statement you write in three parts. You prove it for the reference, for every input. It must be false on every hand mutant and on every systematic mutant the course's own statement kills, so an equivalent mutant never counts against you. And its body may use only the item's **vocabulary**, a list of allowed names, which never contains the reference or the mutants: `fun f => f = toMinSec` kills every mutant and says nothing about minutes.

:::fold Write something before opening: a statement says `(f s).1 = s / 60 ∧ (f s).2 = s % 60`. Is that a specification, or the reference again?
It is the reference's code in disguise: if the code is wrong, the statement is wrong with it, and no wrong version can teach you anything. The vocabulary does not catch it, because every statement may use `/` and `%`. Where such a copy would pass, an item refuses `/` and `%` by its own rule, and its README says so; the Core exercise `12-04-ex2` does. A formula is a legitimate full statement when it describes the answer differently from the code under review and you can check it by eye. For the Warm-up's rounding, `f n = (n + 5) / 10 * 10` is such a formula, and the Warm-up accepts it.
:::

Deciding is only as good as the statement. `demos/KillFails.lean` tries to kill `zeroSort` with "sorted, and the input's length", over four sample lists:

:::read-the-error 12-honest-statements/demos/KillFails
- Lean underlines the `decide` on line {{fact 12-honest-statements/demos/KillFails first_error_line}}, the line that was asked to prove the kill.
- The message says that `decide` proved the proposition false. `decide` ran to the end and computed an answer: the kill, `¬ ∀ xs ∈ samples, …`, is false. Nothing went wrong with the tactic.
- The real cause is the statement. `zeroSort` returns {{fact 12-honest-statements/demos/SortLadder#zeroOut eval}} on the running input: sorted, and as long as the input. The statement holds on every sample, so the mutant survives.
- The fix is a stronger statement, not a different tactic. With the counts clause of `SortsTo`, `zeroSort` dies, as in 12-01.
:::

### When Lean cannot decide it: kills

Some statements cannot be evaluated even on one input. Here is the statement of the Core math exercise of {{lesson 12-01}}, "`f` reaches every even number", from its solution:

```lean
def CoversEvens (f : Nat → Nat) : Prop :=
  ∀ m, 2 ∣ m → ∃ n, f n = m
```

It has a `∃` inside a `∀`: to check one `m`, Lean would have to search all `n`, so you prove the verdicts yourself. The test objects are functions: `double n` is `2 * n`; `subtractC c n` is `n - c`, so `subtractC 3` sends 5 to 2 and 2 to 0 (truncated subtraction); `quadruple n` is `4 * n`, which never reaches 2. You write the definition and prove the locked theorems about it: `holds_ref : CoversEvens double`, which says it holds for the reference object, and one `kills_…` theorem per wrong object, each a `¬`, such as `kills_quadruple : ¬ CoversEvens quadruple`.

Single objects are not enough. `fun f => f = double` holds for `double` and fails for every other function, so it passes `holds_ref` and every single kill, and it is useless. A **holds family**, `holds_family (c : Nat) : CoversEvens (subtractC c)`, asks the definition to accept infinitely many functions, which no finite list of objects does. A **kills family**, `kills_cap (k : Nat) : ¬ CoversEvens (capAt k)`, where `capAt k` doubles but never passes `2 * k`, asks it to reject infinitely many. The finite stand-in "reaches 0 and 2" passes every single theorem and fails `kills_cap` at `k = 1`. A second kills family catches the next stand-in: `skipAt k` doubles up to `k`, then jumps by 2, so it misses `2 * k + 2` and no other even number, and "reaches 0 and 2, no largest output" fails `kills_skip` at `k = 1`. Here is what the vacuity guard and those stand-ins do against the locked theorems: <!-- lint-allow: number reason=input values in statements, not counts -->

| Candidate definition | `holds_ref` | a single `kills_…` | `holds_family` | `kills_cap` | `kills_skip` |
|---|---|---|---|---|---|
| `True` | holds | fails | holds | fails | fails |
| `False` | fails | holds | fails | holds | holds |
| "is one of the listed objects" | holds | holds | fails | holds | holds |
| "reaches 0 and 2" | holds | holds | holds | fails | fails |
| "reaches 0 and 2, no largest output" | holds | holds | holds | holds | fails |
| the real definition | holds | holds | holds | holds | holds |

The first three rows are what `./prove dev vacuity` tries on every kills item. Families on both sides rule out the stand-ins in this table. No finite set of families pins a definition, though: one with a hand-made exception, "covers the evens, or misses exactly 2 and 4 and reaches every other even number", passes every locked theorem of the exercise. So the vacuity guard and a human read of the definition stay in the loop. The vocabulary adds one more guard: a definition may not name the test objects, so the check refuses `fun f => f = double` whatever its theorems say.

The same shape appears in mathematics and in code: a definition, or a statement, is tested against answers you already know.

:::two-handed math name="divides, from scratch"
Write "`a` divides `b`" without `∣` (read "divides", typed `\mid`). `demos/DividesCandidates.lean` tests three tempting candidates against known cases:

```lean
/-- Candidate: `b` is a positive multiple of `a`. -/
def DividesPos (a b : Nat) : Prop := ∃ k, 0 < k ∧ b = a * k
```

`pos_rejects_zero` proves `¬ DividesPos 3 0`, yet 3 divides 0. `DividesRev`, with the arguments the wrong way round, accepts 12 and 3. The third candidate lists the test cases:

```lean
/-- Candidate: the test cases, listed. -/
def DividesListed (a b : Nat) : Prop := (a = 3 ∧ b = 12) ∨ b = 0
```

It passes the single cases it lists and fails the family "`a` divides `a * k`" already at `a = 2`, `k = 1` (`listed_misses_family`). Edge cases at 0 are where candidate definitions differ. `0 ∣ 0` is true (`zero_dvd_zero` in the same file): that is the standard definition, `a ∣ b` when `b = a · k` for some `k`, and it is why `DividesPos` is wrong. The Core math exercise locks in the other side of the edge, `kills_zero_five : ¬ Divides 0 5`, which the swapped-arguments candidate fails. <!-- lint-allow: number reason=input values in statements, not counts -->
:::

:::two-handed code name="minutes and seconds"
`examples/MinSecSpec.lean` takes the teammate's `weakSpec` and kills one mutant by hand:

```lean
theorem kill_base100 : ¬ weakSpec base100 := by
  intro h -- @at k1
  have h100 := h 100 -- @at k2
  unfold base100 at h100 -- @at k3
  simp at h100 -- @at k4
```

After `intro h`, `h` says the statement holds for `base100` and the goal is `False`. One input is enough: `have h100 := h 100` takes the statement at 100 seconds. `unfold base100 at h100` puts the body of `base100` into `h100`, and `simp` computes both sides and finds them different. The same file proves `weak_accepts_allSeconds`: `(0, s)` survives.
:::

:::state 12-honest-statements/examples/MinSecSpec@k2 after

A kill is a counterexample written as a proof. `intro h` and `have h100 := h 100` are SAFE moves (04-03): neither can make a provable goal unprovable. Choosing the input 100 is the creative step: a pick such as 0 gives a true `h100` and no clash. <!-- lint-allow: number reason=input values in statements, not counts -->

:::familiar math
You know this move: to refute "for all `s`, P(s)", exhibit one `s` where P fails. `have h100 := h 100` is the exhibit, and the rest of the proof checks that P fails there.
:::

:::fold Write something before opening: why unfold `base100` before `simp`?
`simp` rewrites with the equations it is given and the ones registered for it. `base100` is a definition of this file, so `simp` has no equation for it until you unfold it, and it stops. `demos/SimpNeedsUnfold.lean` pins that:

```lean
/-- error: `simp` made no progress -/
#guard_msgs in
theorem kill_no_unfold : ¬ weakSpec base100 := by
  intro h
  have h100 := h 100
  simp at h100
```
:::

The kill fills the third row of the statement card from 12-01, and the survivor shows what is still missing from it:

| Row | `weakSpec` |
|---|---|
| In words | 60 times the minutes, plus the seconds, gives back `s`, for every `s` |
| In Lean | `∀ s : Nat, 60 * (f s).1 + (f s).2 = s` |
| Rules out | `base100`, by `kill_base100`; it does not rule out `allSeconds` |

:::paper
Claim: `base100` does not satisfy the teammate's statement. Suppose it did. Then for every `s`, 60 times the first part of `base100 s`, plus its second part, is `s`. Take `s = 100`. Dividing 100 by 100 gives 1 with remainder 0, so `base100 100` is the pair (1, 0), and 60 · 1 + 0 = 60, which is not 100. The assumption fails at one input, so it is false. One input is enough because the statement claims something for every `s`.
:::

:::not-proved
Mutation shows that a statement rejects the wrong versions someone listed or the engine generated, on the inputs it tried. It does not show that the statement rejects wrong versions nobody listed, or that it is the full specification. The evidence table of {{lesson 12-05}} gives it one row. Decided kills also trust `decide`'s evaluation on the hidden inputs; proved kills cover what their theorems say.
:::

:::from-code
Mutation testing is also a software practice, with tools such as PIT and Stryker. There the tests are fixed and the code is mutated, and a surviving mutant points at a missing test. Here the statement plays the part of the test suite, and a survivor points at a missing clause. The equivalent-mutant problem is the same in both.
:::

:::from-math
A kill is a counterexample to a definition that is too weak. You already test a definition against standard examples before you trust it: a definition of "continuous" must accept `x ↦ x` and reject a step function. A family theorem is the same test for a whole class of examples at once: it stops a definition from memorising its test cases, though no finite set of families pins a definition down, so you still read the definition itself.
:::

:::deeper
Mutation testing starts with Richard DeMillo, Richard Lipton and Frederick Sayward, "Hints on Test Data Selection: Help for the Practicing Programmer" (IEEE Computer, 1978). <!-- lint-allow: number reason=a publication year, not a count --> Two ideas justify small mutants. The **competent programmer hypothesis** says real programs are close to correct, so their faults look like small changes. The **coupling effect** says tests that catch the simple faults tend to catch the complex ones built from them. Neither is a theorem; both are observations about programs, studied since. The equivalent-mutant problem has a sharper answer: deciding whether a mutant computes the same function as the reference is undecidable in general, by Rice's theorem, because it is a question about what a program computes. That is why the course counts only mutants its own statement kills: for each one, it has a witness that the mutant is not equivalent.
:::

## IN YOUR EDITOR

Open `chapters/12-honest-statements/examples/MinSecSpec.lean` and put the cursor at the end of the `unfold base100 at h100` line of `kill_base100`. The Infoview shows:

:::state 12-honest-statements/examples/MinSecSpec@k3 after

`h100` is the teammate's statement at one input, with the body of `base100` in the place of `f`. Move to the `simp` line, where the goal closes. Then read `weak_accepts_allSeconds`, the survivor.

Check this lesson's exercises from the repository root:

```sh
./prove check 12-04
```

The example itself passes; here is its report:

:::expected 12-honest-statements/examples/MinSecSpec

## PRACTICE

These items have no browser version: they are graded by mutation and by kills, which only `./prove check` runs, so work on them on your machine.

**Warm-up** (`12-04-ex1`, 5 minutes): a teammate's statement for `roundToTen` lets a wrong version through; add the clause that rejects it, and prove the result for `roundToTen`.

**Core**, in two lens variants; do either (8 minutes each).

- `12-04-ex2` (code): write the statement for `toMinSec` and watch the check try it on wrong versions; then run `./prove mutate` on your own file and read its verdicts.
- `12-04-ex2m` (math): define "divides" without `∣`, and prove the kills and families that test your definition.

**Off the clock.** `12-04-st` asks you to read two kill attempts in `examples/KillAttempts.lean`, one that closes and one that cannot, and to say which statement a mutant survives and whether it is equivalent.

:::exercises

## EXPLAIN IT

Open `chapters/12-honest-statements/NOTES.md` (run `./prove notes 12` first if it does not exist yet) and answer the three prompts under 12-04, about the Core exercise you did (`12-04-ex2` or `12-04-ex2m`). For the second prompt, name a clause or a theorem and the wrong version it rejects. For the third, say which wrong versions your check never tried.

Compare your answers with "12-04 check your explanation" in `chapters/12-honest-statements/HINTS.md`.

## CARDS

```card
id: 12-04-a
q: What is a kill, and how do you prove one?
a: A kill is a proof that a statement is false for a wrong version, `¬ spec mutant`. Assume the statement (`intro h`), take it at one input where the mutant's output is wrong (`have h1 := h 100`), and let the computation show the clash (`simp at h1` or `omega`). When the statement is decidable, the engine finds the input by `decide` on a list of inputs.
```

```card
id: 12-04-b
q: Why does a kills item need a family theorem, and not only one reference object?
a: A definition that lists the objects, such as `fun f => f = double`, holds for the reference and fails for every single wrong object, so it passes `holds_ref` and each `kills_…`. A holds family asks the definition to accept infinitely many objects (every `subtractC c`), which no finite list can do; a kills family asks it to reject infinitely many (every `capAt k`), which stops a finite stand-in such as "reaches 0 and 2". Families on both sides rule out the stand-ins the item lists; no finite set of them pins a definition, so the vacuity guard and a human read of the definition stay in the loop.
```
