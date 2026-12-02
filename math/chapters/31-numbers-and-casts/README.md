---
chapter: 31
title: Numbers and the casts between them
part: ""
branch: math
package: math
skills: [adversarial-inputs, search]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 31 · Numbers and the casts between them

Both sides of this statement read "2 minus 3, as an integer". Lean proves that they are different:

```lean
example : ((2 - 3 : ℕ) : ℤ) ≠ (2 : ℤ) - 3 := by decide
```

Here is the value of each side:

```lean
/-- info: 0 -/
#guard_msgs in
#eval ((2 - 3 : ℕ) : ℤ)

/-- info: -1 -/
#guard_msgs in
#eval (2 : ℤ) - 3
```

On the left, the subtraction happens among natural numbers, where it stops at 0, and only the result becomes an integer. On the right, both numbers become integers first. The step that turns a natural number into an integer is a *cast*, printed `↑` and read "cast". Where it sits decides which subtraction you get, and in a theorem that is the difference between the statement you meant and one that is true for another reason, or vacuous.

This chapter makes `ℕ`, `ℤ`, `ℚ` and `ℝ` something you can reason about precisely: the type of every numeral, casts as functions, Mathlib's algebra tactics by territory, the values Lean gives to `x / 0`, and inequalities proved by hand.

## Before you start

**Assumed knowledge:** chapter 30 (the math package is set up; `ℕ`, `ℤ`, `ℚ`, `ℝ` as notation; Mathlib's first tactics). From the spine: truncated subtraction ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane), `calc` and `omega` ({{lesson 07-05}}), `simp` ({{lesson 10-01}}), the cast `omega` handled in {{lesson 10-02}}, and junk values ({{lesson 12-03}}). The mathematics is school algebra; no analysis is assumed.

**Time:** about {{time 31 code}} on the Code lens, {{time 31 math}} on the Math lens and {{time 31 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a program cannot hold a real number in full, and `/` and `-` change meaning with the type of their arguments.
- **Mathematicians:** the inclusion ℕ ⊂ ℤ ⊂ ℚ ⊂ ℝ is a function here, and `↑(a + b)` and `↑a + ↑b` are different terms until a lemma says they are equal.
- **Students:** many tactics arrive in five lessons; the chapter maps their territories.
- **Curious self-learners:** the symbol `2` names four different objects; 31-01 shows how to tell them apart.
- **Main misconception:** the arrow `↑` is decoration (M53).

## Lessons

None of these lessons is on the Essentials path. Each has a Warm-up, a Core and a read-the-proof-state item; 31-04 adds the chapter's Mixed item and 31-05 its Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 31-01 | Four number systems, one notation | how a numeral gets its type; one expression, four values; a real number as a Cauchy sequence |
| 31-02 | Casts are functions | `↑` as a function, the cast lemmas, and `push_cast`, `norm_cast`, `exact_mod_cast`, `zify` |
| 31-03 | The algebra toolbox, part 1 | `ring`, `linarith`, `norm_num`, `positivity`, each with its territory |
| 31-04 | Junk values in fields | `x / 0 = 0` and the guards it calls for; `field_simp`, `nlinarith`, `qify`, `lift`; milestone 6 |
| 31-05 | Inequalities and targeted algebra | `gcongr` and side conditions, the two-square inequality by `calc`, `linear_combination`, `ring_nf`, `nth_rw` |

Also here: the review (`31-review`), the AI item (`31-ai1`), and Gate 31 with its twin.

## Run it

Math items need the math package, set up once in lesson 30-01 (`cd math && lake exe cache get`). Then, from the repository root:

```sh
./prove check 31-01
./prove check --gate 31
```

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/31-numbers-and-casts/
- `CONCEPTS.md`, `HINTS.md`, `PREDICT.md`; solutions in `math/solutions/chapters/31-numbers-and-casts/`.
- Further reading: [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), "Basics"; Lewis and Madelaine, "Simplifying Casts and Coercions"; Buzzard, "Division by zero in type theory: a FAQ".
