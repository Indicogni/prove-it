---
chapter: 40
title: Dependent types in practice
part: ""
branch: mastery
package: core
skills: [abstraction]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 40 · Dependent types in practice

A type can say how long a list is: then reading its first value needs no check, and zipping two lists of different lengths is refused before any program runs. That power has a price. `xs` is a vector of numbers whose length, `n`, is part of its type, and `h` says that `n` is 2. One rewrite should finish the job:

```lean
theorem two_values {n : Nat} (xs : Vec Nat n) (h : n = 2) : xs.toList.length = 2 := by
  rw [h]
```

Lean refuses:

{{output 40-dependent-types/demos/HiddenIndex}}

The equation is true, and the goal does not even show `n`. So what is Lean protecting you from? The answer is in the type of `xs`. This chapter is about types that mention values, and the four skills they cost: defining functions whose types compute, matching on values that other types mention, rewriting when something depends on the term you rewrite, and deciding when an invariant belongs in a type at all.

## Before you start

**Assumed knowledge:** the spine and one branch: inductive predicates and `cases` on them (08-06); why `n + 0` computes and `0 + n` does not (07-01); `rw` and `rw … at` (07-02, 07-03); `induction … generalizing` (08-04); `simp` (10-01); `omega`. Subtypes and `Fin` come from chapter 21 on the software paths and from lesson 40-00 on the mathematics paths.

**Time:** about {{time 40 code}} on the Code lens, {{time 40 math}} on the Math lens and {{time 40 both}} on Both. Lesson 40-00 is on the mathematics Mastery path only.

## Who finds this chapter hard, and why

- **Software engineers:** `n` in `Vec Nat n` is a value, and Lean computes with it to accept a definition.
- **Mathematicians:** `Vec Nat (0 + n)` and `Vec Nat n` are different types until a proof connects them.
- **Students:** `rw` now refuses with a word, "motive", that lesson 40-03 defines.
- **Curious self-learners:** most errors here are Lean refusing to build a term that would not make sense; each lesson reads one.
- **Main misconception (M36):** "motive is not type correct" means Lean is broken. It means something in the goal has a type that mentions the term you are rewriting.

## Lessons

Each lesson has a Warm-up, a Core in a code and a math variant, and a read-the-proof-state item.

| ID | Lesson | What it covers |
|---|---|---|
| 40-00 | Values that carry proofs: subtypes and `Fin` from zero | a number packed with its proof (mathematics paths only) |
| 40-01 | Indexed families | `Vec α n` and lengths that compute |
| 40-02 | Dependent pattern matching | matches that drop impossible cases; `cases h : e`; `nofun` |
| 40-03 | Motives | why `rw` refuses, and `cases h`, `generalize`, `simp only` (`conv` read only) |
| 40-04 | `cast` and equality of types | `cast`, `HEq`, and what a cast costs later |
| 40-05 | Choosing a design | a length inside the type or beside it |

Also here: a Stretch in 40-05 (and a Mathlib Stretch on the math lens), a Mixed item (`40-mx`), the review (`40-review`), one AI item (`40-ai1`), and Gate 40, an evaluator for a small language whose terms carry their type, with its twin, `zip` and `transpose` for vectors.

## Run it

```sh
./prove check 40-01
./prove check --gate 40
```

## Skills

`abstraction`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/40-dependent-types/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 40` writes your `NOTES.md`.
- Solutions: `solutions/chapters/40-dependent-types/`.
- Further reading: "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); "Programming with Dependent Types" in [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/Programming-with-Dependent-Types/); Thierry Coquand, "Pattern Matching with Dependent Types" (1992); C. McBride, ["Elimination with a Motive"](https://doi.org/10.1007/3-540-45842-5_13), TYPES 2000, LNCS 2277 (2002), which explains motives for `cases` and `induction`. <!-- lint-allow: number reason=publication years and a series number, not counts -->
