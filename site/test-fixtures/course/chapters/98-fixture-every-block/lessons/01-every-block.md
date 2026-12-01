---
id: 98-01
title: Every block, one disjunction
minutes: 40                        # authored core minutes, <= 45
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [rcases, left, right]
constructs: [∨, Or.inl, Or.inr]
requires: []
lens: both
lab: proof-theater
lab_model: 98-fixture-every-block/examples/OrSwap
figures: [I900]
recall: []
skills: [reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This is the only fixture lesson, so there is nothing to recall yet. The site shows due cards here once you have rated some.

## COMMIT

You have a hypothesis `h : p ∨ q` and the goal is `q ∨ p`. You type `rcases h with hp | hq` on the next line.

```commit
id: a
kind: choice
prompt: What does Lean's Infoview show after the `rcases` line?
choice: x | One goal, with both `hp` and `hq` in context. | misc=M14
choice: y | Two goals, one with `hp : p` and one with `hq : q`. | correct
choice: z | Lean has to choose a side first, so it picks one case for you. | misc=M22
feedback: x | A proof of `p ∨ q` holds one of the two, never both. `rcases` gives you one goal per way the hypothesis could have been built.
feedback: y | Right. Each case gets its own goal and its own hypothesis.
feedback: z | Splitting a hypothesis involves no choice at all: you get every case. The choice comes later, when you prove a disjunction.
```

```commit
id: b
kind: number
prompt: How many goals are open right after the `rcases` line?
answer: {{fact 98-fixture-every-block/examples/OrSwap#s2 goals_after}}
band: exact | Exactly what Lean shows.
band: close | Within 10 %.
band: low   | Too few. A proof of an or can come from either side, and each side needs its own goal. | misc=M14
band: high  | Too many. There are as many goals as ways to build the hypothesis. | misc=M22
band: other | Count the constructors of the disjunction: there is one goal per constructor. | misc=M14
```

## LAB

:::lab proof-theater model=98-fixture-every-block/examples/OrSwap caption="What you're looking at: the proof of or_swap one tactic at a time, with the goals exactly as Lean printed them. Step with the arrow keys."
Before you step, guess how many goals each line leaves. Turn on predict mode to commit to a count first.
:::

:::reveal a
After `rcases h with hp | hq` the Infoview shows two goals, tagged `inl` and `inr`:

:::

:::reveal b
Lean shows {{fact 98-fixture-every-block/examples/OrSwap#s2 goals_after}} goals at that point. Here is the state, generated from the file:
:::

:::state 98-fixture-every-block/examples/OrSwap@s2 both

:::misconception M22 src=chapters/98-fixture-every-block/examples/OrSwap.lean
The split at `s2` is labelled SAFE: it cannot make the goal unprovable. The CHOICE comes on the next line, when you pick `right`.
:::

:::lab tactic-predictor model=98-fixture-every-block/examples/OrSwap caption="What you're looking at: the goal after intro h, and what Lean recorded for each tactic someone might try there."
:::

:::lab truth-table model=98-fixture-every-block/connectives caption="What you're looking at: each formula's truth table, computed in your browser. CI checks every shipped verdict in Lean with decide."

:::

:::lab quantifier-game model=98-fixture-every-block/order caption="What you're looking at: statements over a small domain. Say whether each is true, then play the side your answer backs."
:::

:::lab mutation-arena model=98-fixture-every-block/Cap caption="What you're looking at: four candidate statements about capAt10 and the wrong versions each one rejects, as Lean decided."
:::

:::lab goal-tree model=98-fixture-every-block/examples/OrSwap dead=98-fixture-every-block/demos/WrongSide@s3 caption="What you're looking at: the goals of or_swap as a tree that grows one tactic at a time, with a wrong choice drawn as a dead end."
:::

:::lab evaluation-stepper model=98-fixture-every-block/double caption="What you're looking at: double 3 and sumTo 3 computed one rule at a time, and 0 + n, where computing stops."
:::

:::lab plausible-proof model=98-fixture-every-block/demos/SwapClaim caption="What you're looking at: an assistant's proof that reads well. Mark the lines you doubt and pick a tag before the tools speak."
:::

## REASON

If you picked "both in context", you read `p ∨ q` as "p and q". A proof of a disjunction carries one side and a tag saying which one.

:::fold Write something before opening: why does rcases give two goals?
`Or` has two constructors, `Or.inl` and `Or.inr`. A proof of `p ∨ q` was built by one of them, and the proof that uses it must work for both.
:::

:::familiar code
If you program, a disjunction behaves like a tagged union with two variants, and `rcases` is the match over it.
:::

:::familiar math
If you write proofs, this is proof by cases: assume `p` and finish, then assume `q` and finish.
:::

:::two-handed code name="the access check"
An access rule says a request passes if it has a token or a session. Swapping the order of the rule must not change who gets in.
:::

:::two-handed math name="the divisor swap"
If 2 divides `n` or 3 divides `n`, then 3 divides `n` or 2 divides `n`. The proof has the same shape as the access check.
:::

The whole proof, as Lean steps through it:

:::steps 98-fixture-every-block/examples/OrSwap
:::

The same proof as a tree of goals, one arrow per tactic:

:::tree 98-fixture-every-block/examples/OrSwap dead=98-fixture-every-block/demos/WrongSide@s3
:::

:::figure I900 caption="What you're looking at: proving an or means picking one door; using an or means walking through both." misread="you must open both doors to prove p ∨ q"

The file the lab shows:

```lean
theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h -- @at s1 -- @safe
  rcases h with hp | hq -- @at s2 -- @safe
```

After `right`, the goal in the first case is {{goals 98-fixture-every-block/examples/OrSwap@s3}}. The tactics are {{tactic rcases}}, {{tactic left}} and {{tactic right}}; the constructors are {{name Or.inl}} and {{name Or.inr}}.

:::math src=https://leanprover.github.io/theorem_proving_in_lean4/propositions_and_proofs.html
Disjunction elimination: from `p ∨ q`, a proof of `r` from `p` and a proof of `r` from `q`, conclude `r`.
:::

:::lean src=chapters/98-fixture-every-block/demos/WrongSide.lean
Picking the wrong side does not fail at `left`; it fails one line later, at `exact`, where the types disagree.
:::

:::read-the-error 98-fixture-every-block/demos/WrongSide
- The squiggle is under `hp`, on the `exact` line.
- "has type `p`" is what you gave; "expected to have type `q`" is the goal.
- The cause is the line above: `left` chose `q`.
:::

:::paper
Assume `p ∨ q`. In the first case we have `p`, so `q ∨ p` holds by its right side. In the second case we have `q`, so `q ∨ p` holds by its left side. Both cases give `q ∨ p`.
:::

:::built-but 98-fixture-every-block/examples/OrSwap prompt="The check passed. What does the green line not tell you about a program that swaps two flags?"
It says the theorem about propositions holds. It says nothing about any function on Booleans unless a statement connects them, and none here does.
:::

:::from-code
An `rcases` pattern `hp | hq` reads like the arms of a `match` on a two-variant enum.
:::

:::from-math
This is the ∨-elimination rule of natural deduction. {{live 98-fixture-every-block/examples/OrSwap#or_swap}}
:::

:::deeper
The term behind the tactic proof is a call to `Or.elim`, the recursor's friendlier face.
:::

:::preview Read, do not write yet: a one-line version
```lean
theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
```
:::

:::not-proved
This proof establishes `q ∨ p` from `p ∨ q` for every pair of propositions, and nothing else. It assumes no hypotheses beyond `h` and uses no axioms. It says nothing about Boolean code, and nothing about whether this statement is the one your program needs. The kernel is the trusted base.
:::

:::not-proved scope=system
A system that relies on swapped flags gains nothing from this theorem until a statement links its code to these propositions.
:::

| Tactic | Goal shape it needs | What it leaves |
|---|---|---|
| `rcases h with hp \| hq` | a hypothesis `h : p ∨ q` | one goal per side |
| `left` | an or goal | its left side |

> Lean has no opinion about what you meant.

1. Split the hypothesis.
2. Pick a side in each case.

<!-- lint-allow: number reason=demonstrates the marker; the count is fixed by the fixture -->
The fixture proof has 6 steps.

## IN YOUR EDITOR

Open `chapters/98-fixture-every-block/examples/OrSwap.lean` and put the cursor at the end of the `rcases` line. The Infoview shows:

:::state 98-fixture-every-block/examples/OrSwap@s2 after

Run the check from the repository root:

```sh
./prove check 98-01
```

You should see:

:::expected 98-fixture-every-block/examples/OrSwap

The whole output, inline:

{{output 98-fixture-every-block/examples/OrSwap}}

The ordered steps, inline:

{{steps 98-fixture-every-block/examples/OrSwap}}

Course versions: Lean {{version lean}}, Mathlib {{version mathlib}}, facts from {{date build}}.

```toml
expect = "pass"
goal = "pass"
```

```text
A plain text block.
```

## PRACTICE

**Warm-up**, then **Core** in a code and a math variant.

:::exercises

## EXPLAIN IT

Write the three answers in your notes before you open the check.

## CARDS

```card
id: 98-01-a
q: How many goals does `rcases h with hp | hq` leave when `h : p ∨ q`?
a: Two: one per constructor of `Or`, tagged `inl` and `inr`.
```

```card
id: 98-01-b
q: Which step in `or_swap` is a choice?
a: Picking a side of the goal, with `left` or `right`. Splitting the hypothesis is safe.
```
