---
chapter: 05
title: Connectives: state, prove, use
part: II
branch: spine
package: core
skills: [reading-goals, intent]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05 · Connectives: state, prove, use

Two theorems with the same shape. Swapping the sides of an "and" takes three lines:

```lean
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩
```

Swapping the sides of an "or" needs two cases:

```lean
theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq
```

Could you build the swapped "or" the way the first proof builds the swapped pair, with angle brackets? Lesson 05-02 opens by asking you to predict what Lean does. And why does an "or" need two cases? This chapter answers that for every connective: how to **state** it, how to **prove** it, and how to **use** a proof of it that someone hands you.

## Before you start

**Assumed knowledge:** chapters 03 and 04: a statement is a type and a proof is a value; reading a proof state; `intro`, `apply`, `exact`, `constructor`, `have`. No logic course is assumed.

**Time:** about {{time 05 code}} on the Code lens, {{time 05 math}} on the Math lens and {{time 05 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a proof of `p → q` is a function waiting for an argument, not an `if` that runs, and a proof of `p ∨ q` must be handled both ways.
- **Mathematicians:** each step you skip on paper needs a named move, and excluded middle, which classical mathematics takes for granted, shows up in the axiom list.
- **Students:** the same symbol needs a different move in the goal than in a hypothesis. The grid in 05-01 is the map.
- **Curious self-learners:** many new tactics arrive here, at most four per lesson; the grid keeps them in one place.
- **Main misconception:** reading `A → B` as "A, hence B" (M14).

## Lessons

[E] marks the Essentials lessons. All six are on the Essentials path. Each has a Warm-up, a Core (code or math variant) and a read-the-proof-state item; 05-04 adds a Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 05-01 [E] | Implication and conjunction | an arrow is a function; a conjunction is a pair; the grid |
| 05-02 [E] | Disjunction is an inductive with two constructors | using an "or" splits into cases; SAFE and CHOICE moves |
| 05-03 [E] | False has no constructors; ¬P is P → False | why `False` proves anything; negation as an arrow |
| 05-04 [E] | If and only if | `↔` as two arrows; goals with names |
| 05-05 [E] | Vacuous truth | truth tables; hypotheses that never hold; witnesses |
| 05-06 [E] | Contradiction, contrapositive and classical reasoning | four moves that look alike; the classical de Morgan law |

Also here: the review (`05-review`), two AI items (`05-ai1`, `05-ai2`), and Gate 05 with its twin.

## Run it

```sh
./prove check 05-01
./prove check --gate 05
```

## Skills

`reading-goals` and `intent`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/05-connectives/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 05` writes your `NOTES.md`.
- Solutions: `solutions/chapters/05-connectives/`.
- Further reading: Gerhard Gentzen's natural deduction (1935) for the prove and use rules; Patrick Massot, "Teaching Mathematics Using Lean and Controlled Natural Language" (ITP 2024, §2), for safe reversible and creative steps; "Propositions and Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/).
