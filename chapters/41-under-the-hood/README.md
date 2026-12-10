---
chapter: 41
title: Under the hood: universes, axioms, the kernel and trust
part: ""
branch: mastery
package: core
skills: [evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 41 · Under the hood: universes, axioms, the kernel and trust

Excluded middle, `p ∨ ¬p` for every proposition `p`, is a theorem in Lean's library. Ask Lean what it rests on (`demos/EmHook.lean`):

```lean
/-- info: 'Classical.em' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Classical.em
```

`Classical.choice` picks an element out of a type. Why would a statement about truth need it? Lesson 41-03 answers with a proof you can step through.

Every green check in this course has rested on a small kernel and those three names. This chapter opens the box: what the kernel knows, what the axioms buy, what unfolding may do, and what each rung of the trust ladder establishes.

## Before you start

**Assumed knowledge:** the spine (especially 03-03, 05-06, 07, 08, 09-03 or 33-02, 12-05) and a finished branch. Quotients come from 32-05 on the math paths and from lesson 41-00 on the software path.

**Time:** about {{time 41 code}} on the Code lens, {{time 41 math}} on the Math lens and {{time 41 both}} on Both.

## Who finds this chapter hard, and why

- **Software engineers:** a type of types, and a function that exists in proofs but cannot run.
- **Mathematicians:** a quotient is a new type, and choice reaches `2 + 2 = 4` over ℝ.
- **Students:** the ideas are about Lean itself; each comes with a `#print` you can run.
- **Curious self-learners:** "the kernel checked it" gets its exact meaning and limits.
- **Main misconception:** the tactics decide whether a proof is right (M8). They build a term; the kernel re-checks it.

## Lessons

| ID | Lesson | What it covers |
|---|---|---|
| 41-00 | Equivalence relations and quotients from zero | software path only: relations, classes, `Quotient`, well-defined functions |
| 41-01 | Universes | the tower of `Sort`s, why `Type : Type` is refused, where a `∀` lands |
| 41-02 | What `inductive` generates | recursors, and how `match` and `induction` become them |
| 41-03 | The three axioms | `propext`, `Quot.sound`, `Classical.choice`, Diaconescu, footprints |
| 41-04 | Proof irrelevance, `Decidable`, transparency, computability | equal proofs, what `decide` runs, what each tactic may unfold |
| 41-05 | The trust ladder in full | kernel replay, `lake check`, `lake comparator`, its sandbox, external kernels |

Also here: a Stretch in 41-03, the Mixed item (`41-mx`), the review (`41-review`), one AI item (`41-ai1`), and Gate 41 (the integers as a quotient of pairs, plus a trust audit) with its twin. `CONCEPTS.md` has each lesson's ideas in full.

## Run it

```sh
./prove check 41-01
./prove axioms chapters/41-under-the-hood/demos/Footprints.lean
./prove check --gate 41
```

## Skills

`evidence`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/41-under-the-hood/
- `CONCEPTS.md`, `HINTS.md`, `PREDICT.md`; `./prove notes 41` writes your `NOTES.md`.
- Solutions: `solutions/chapters/41-under-the-hood/`. The Mathlib files 41-03 and 41-05 quote are under `math/chapters/41-under-the-hood/`.
- Further reading: "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/).
