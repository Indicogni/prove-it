---
id: D2-math-twin
tier: drill
minutes: 120
lesson: 31-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D2, math, twin: sequences that move in bounded steps

This variant is in the math package: it needs Mathlib (`cd math && lake exe cache get`, once, lesson 30-01). The drill's rules, time and verdict are in `drills/mastery/D2/README.md`.

## Requirement

<!-- lint-allow: number reason=the first terms of the supplied sequences and their step bounds, as the file defines them; not counts -->
A sequence of integers `a : ℕ → ℤ` **moves in steps of at most `K`** when no two consecutive terms are further apart than `K`: for every index `n`, the distance from `a n` to `a (n + 1)` is at most `K`. The sequence 1, 4, 7, 10, … moves in steps of at most 3; the sequence 1, -1, 1, -1, … in steps of at most 2; the squares 0, 1, 4, 9, … have no such bound, because their steps grow.

1. Write the definition `Steady (K : ℤ) (a : ℕ → ℤ) : Prop` in region `s1`. Distances are absolute values: the distance from `x` to `y` is `|x - y|`.
2. Prove the twelve theorems below it: sequences with a bound, sequences without one, three rules that build bounds, a sign fact, and two consequences that make the definition useful: after `n` steps from term `m`, a steady sequence has moved at most `K * n`; and for every tolerance `ε` there is one number of steps `δ` that keeps the sequence within `ε`, from whichever term it starts, the shape of uniform continuity.

Nobody grades the definition by reading it. The theorems were chosen so that each misreading of the prose the course tried makes at least one of them false.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `SteadySteps.lean` | `SteadySteps` | `Steady` | `(K : ℤ) (a : ℕ → ℤ) : Prop` | the body, `s1` |
| | | `ramp`, `flip`, `squares` | `3 * n + 1`; `(-1) ^ n`; `n ^ 2`, as integers | read |
| | | `steady_affine` | `(c d : ℤ) : Steady \|c\| (fun n => c * n + d)` | g1 |
| | | `steady_flip`, `steady_ramp` | `Steady 2 flip`, `Steady 3 ramp` | g2, g3 |
| | | `not_steady_ramp_two`, `not_steady_flip_one` | `¬ Steady 2 ramp`, `¬ Steady 1 flip` | g4, g11 |
| | | `not_steady_squares` | `(K : ℤ) : ¬ Steady K squares` | g5 |
| | | `nonneg_of_steady` | `(K : ℤ) (a : ℕ → ℤ) (h : Steady K a) : 0 ≤ K` | g6 |
| | | `steady_mono` | `(K L : ℤ) (a : ℕ → ℤ) (h : Steady K a) (hKL : K ≤ L) : Steady L a` | g7 |
| | | `steady_add` | `(K L : ℤ) (a b : ℕ → ℤ) (ha : Steady K a) (hb : Steady L b) : Steady (K + L) (fun n => a n + b n)` | g8 |
| | | `steady_shift` | `(K : ℤ) (a : ℕ → ℤ) (h : Steady K a) (k : ℕ) : Steady K (fun n => a (n + k))` | g9 |
| | | `steady_far` | `(K : ℤ) (a : ℕ → ℤ) (h : Steady K a) (m n : ℕ) : \|a (m + n) - a m\| ≤ K * n` | g10 |
| | | `steady_uniform` | `(K : ℤ) (a : ℕ → ℤ) (h : Steady K a) : ∀ ε ≥ (0 : ℤ), ∃ δ : ℕ, 0 < δ ∧ ∀ m d : ℕ, d < δ → \|a (m + d) - a m\| ≤ ε` | g12 |
| | | your lemmas | anything you need, in the `helpers` region | optional |

Readings: `|x|` is the absolute value; in `c * n` and `K * n` the natural number `n` is cast to an integer (`↑n`, read "cast of n").

**Vocabulary.** Inside `Steady` you may write `|·|`, `+`, `-`, `*`, `≤`, `<`, `≠`, `=`, the cast from `ℕ` to `ℤ`, numerals and the logic of chapters 03 to 06 (the vocabulary entries `Int` and `Nat` also let in the names under `Int.` and `Nat.`). `ramp`, `flip` and `squares` are refused there.

**Imports.** The tactics `linarith`, `norm_num`, `positivity` and `ring`, and no other module. `push_cast` moves a cast through `+` and `*`; `Int.self_le_toNat` says that an integer is at most its `toNat`.

**Witnesses.** Hidden theorems apply `nonneg_of_steady`, `steady_mono`, `steady_add`, `steady_shift`, `steady_far` and `steady_uniform` to `ramp` and `flip`. You do not write them.

## What the grader checks

`./prove check D2-math-twin` (or `./prove check --drill 2 --twin`) grades `SteadySteps.lean`, with the same checks as the primary: locked statements and supplied sequences, no `sorry` and the standard axioms, the vocabulary, the hidden witnesses, the drills policy and the banned constructs. A pass means your proofs were checked by the kernel against the locked statements; the tactic policy and the banned-construct check are honour-system level; local runs are not a sandbox.

Before you start, the check reports `SteadySteps.lean` "in its starter state".

Done when: `./prove check D2-math-twin` prints "goal met: pass".
