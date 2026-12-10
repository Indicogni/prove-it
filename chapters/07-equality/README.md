---
chapter: 07
title: Equality: computing versus proving
part: II
branch: spine
package: core
skills: [reading-goals, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07 · Equality: computing versus proving

Two equations about a natural number `n`, each proved by `rfl`, the proof that a thing equals itself:

```lean
example (n : Nat) : n + 0 = n := rfl
example (n : Nat) : 0 + n = n := rfl
```

Lean accepts the first and refuses the second, though both are true for every `n`. Is Lean inconsistent, able to prove a statement and also its negation? Lesson 07-01 asks you to predict, then shows why the answer depends on how `+` is defined.

The chapter separates two questions that look like one. Do the two sides compute to the same thing? Then `rfl` proves the equation: the sides are **definitionally equal**. Or does the equation need an argument? Then you supply one: a library fact used with `rw`, which finds one side of an equation in your goal and replaces it with the other; a chain of such steps, written as a `calc`; or `omega`, a tactic that proves many linear arithmetic goals. You also meet the places where rewriting stops.

## Before you start

**Assumed knowledge:** chapters 03 to 06: a statement is a type and a proof is a value; reading a proof state; `intro`, `exact`, `exists` and `obtain`. `rfl` (chapter 01) and the phrase "definitionally equal" (04-01); Peano's `MyNat.add` from chapter 02, which recurses on its second argument.

**Time:** about {{time 07 code}} on the Code lens, {{time 07 math}} on the Math lens and {{time 07 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** `rfl` refuses equations every test would pass, and `rw` misses a `+` hidden inside a function.
- **Mathematicians:** some true equations hold by computation and others need a named lemma, and `rw` refuses a lemma whose left side is not in the goal as written.
- **Students and self-learners:** choosing the rule, its direction and the part of the goal it hits; an error that says `rw` cannot find what is printed in the goal.
- **Main misconception:** if two things are equal, `rfl` proves it (M32).

## Lessons

[E] marks the Essentials lessons. Each lesson has a Warm-up, a Core (code or math variant) and a read-the-proof-state item; 07-05 adds a Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 07-01 [E] | Why `n + 0` reduces and `0 + n` does not | which argument `+` and `*` take apart; `#reduce`, `unfold`, `change` |
| 07-02 [E] | `rw` is find-and-replace with a proven equation | rewriting with library equations and hypotheses, `←`, lemma names, `symm` |
| 07-03 | `rw … at`, and the dagger it leaves | rewriting a hypothesis, `rwa`; why a rewritten value stays behind as `s✝`; `▸` |
| 07-04 | The binder fence | why `rw` cannot reach under `fun x =>` or `∀ x,`; `funext`, `intro`; rewriting inside `List.map` |
| 07-05 [E] | Proofs by calculation, and a first arithmetic closer | `calc` with one reason per link; `omega` for linear arithmetic, and where it stops |

Also here: the review (`07-review`), two AI items (`07-ai1`, a lemma that says something else, and `07-ai2`, a repair to accept with evidence), and Gate 07 with its twin (list identities), each with a paper proof. On the math lens you may take the twin first; the primary is then your retake. Checkpoint CP1 follows on the core paths and on Mathematics express; on the Essentials path it is optional.

## Run it

```sh
./prove check 07-01
./prove check --gate 07
```

## Skills

`reading-goals` and `evidence`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/07-equality/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 07` writes your `NOTES.md`.
- Solutions: `solutions/chapters/07-equality/`.
- Further reading: "Equality" and "Calculational Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/); Per Martin-Löf, *Intuitionistic Type Theory* (1984), for the two kinds of equality.
