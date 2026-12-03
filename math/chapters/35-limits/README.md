---
chapter: 35
title: Limits and continuity
part: ""
branch: math
package: math
skills: [intent, reading-goals]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 35 · Limits and continuity

Two definitions of "the sequence `a` tends to the limit `L`". They use the same symbols, in a different order:

```lean
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε
def TendsTo' (a : ℕ → ℝ) (L : ℝ) : Prop := ∃ N, ∀ ε > 0, ∀ n ≥ N, |a n - L| < ε
-- Does 1 / (n + 1) tend to 0 under each definition?
```

`ε` is read "epsilon" (typed `\epsilon`) and stands for a tolerance; `|a n - L|` is the distance between the term `a n` and the limit. Lean accepts both definitions. Before lesson 35-01, decide for each one whether the sequence 1, 1/2, 1/3, … tends to 0.

## Before you start

**Assumed knowledge:** chapters 30 to 34 (casts, `linarith`, `positivity`, `gcongr`, `Set`) and quantifier order from {{lesson 06-05}}. On paper: limits of sequences, continuity at a point, least upper bounds. If one is new to you, {{lesson 35-00}} teaches all three from zero; skip it only if you answer all four of its predictions correctly, each at 90 % confidence or more.

**Time:** about {{time 35 code}} on the Code lens, {{time 35 math}} on the Math lens and {{time 35 both}} on Both, generated from the lessons' estimates. Lesson 35-00 counts on the Code lens and on Both.

## Who finds this chapter hard, and why

- **Software engineers:** `ε` and `N` look like two parameters. They are moves in a game: the tolerance comes first, and the threshold may depend on it. Mathlib's filters then pay off: in 35-04 a whole ε–N proof becomes one line.
- **Mathematicians:** "choose N > 1/ε" is one line on paper; Lean wants the Archimedean property by name, the cast and every inequality.
- **Students and curious self-learners:** three quantifiers in a row, whose order decides what the definition says; and Mathlib's filters, which look nothing like the textbook until 35-04 builds the bridge.
- **Main misconception:** quantifier order does not matter much (M18). Put `∃ N` first, and only eventually constant sequences have a limit.

## Lessons

| ID | Lesson | What it covers |
|---|---|---|
| 35-00 | Limits on paper, from zero (first time) | sequences, the ε-band, continuity, least upper bounds |
| 35-01 | Your own definition of a limit | `TendsTo`; 1/(n + 1) tends to 0; where the cast goes |
| 35-02 | Limit laws by hand | the ε/2 budget; assembling limits; the squeeze |
| 35-03 | Uniqueness and boundedness | one limit at most; head and tail; no limit |
| 35-04 | Mathlib's limits | filters; the bridge; `filter_upwards`; limits by composition |
| 35-05 | Continuity and big theorems as tools | uniform continuity; intermediate values; `fun_prop`; monotone convergence |

Lessons 35-01 to 35-05 each have a Warm-up, a Core and a read-the-proof-state item. Also here: the review (`35-review`), two AI items (`35-ai1`, `35-ai2`), and Gate 35 with its twin, where you write the definition from prose.

## Run it

```sh
./prove check 35-01
./prove check --gate 35
```

## Skills

`intent` and `reading-goals`.

## Elsewhere

`CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 35` writes your `NOTES.md`. Solutions: `math/solutions/chapters/35-limits/`. Further reading: [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), "Sequences and Convergence" and "Topology".
