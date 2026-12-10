---
id: D2-math
tier: drill
minutes: 120
lesson: 35-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D2, math: functions with a bounded slope

This variant is in the math package: it needs Mathlib (`cd math && lake exe cache get`, once, lesson 30-01). The drill's rules, time and verdict are in `drills/mastery/D2/README.md`.

## Requirement

A function `f : ℝ → ℝ` has **slope at most `K`** when, for every two inputs `x` and `y`, the outputs are at most `K` times as far apart as the inputs: the distance from `f x` to `f y` is at most `K` times the distance from `x` to `y`. Analysts call such a function `K`-Lipschitz, after Rudolf Lipschitz. A line `3 * x + 1` has slope at most 3; the absolute value has slope at most 1; the square function has no such bound, because far from 0 it grows faster than any line.

1. Write the definition `Lip (K : ℝ) (f : ℝ → ℝ) : Prop` in region `s1`. Distances are absolute values: the distance from `x` to `y` is `|x - y|`.
2. Prove the eleven theorems below it, about your definition: functions with a bound, functions without one, three rules that build bounds, a sign fact, and the consequence analysts use most, uniform continuity: for every tolerance `ε > 0` there is one `δ > 0` that works at every point at once.

Nobody grades the definition by reading it. The theorems were chosen so that each misreading of the prose the course tried makes at least one of them false.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `SlopeBound.lean` | `SlopeBound` | `Lip` | `(K : ℝ) (f : ℝ → ℝ) : Prop` | the body, `s1` |
| | | `line`, `square` | `3 * x + 1`; `x ^ 2` | read |
| | | `lip_affine` | `(a b : ℝ) : Lip \|a\| (fun x => a * x + b)` | g1 |
| | | `lip_abs` | `Lip 1 (fun x => \|x\|)` | g2 |
| | | `lip_line` | `Lip 3 line` | g3 |
| | | `not_lip_line_two`, `not_lip_abs_half` | `¬ Lip 2 line`, `¬ Lip (1 / 2) (fun x => \|x\|)` | g4, g11 |
| | | `not_lip_square` | `(K : ℝ) : ¬ Lip K square` | g5 |
| | | `nonneg_of_lip` | `(K : ℝ) (f : ℝ → ℝ) (h : Lip K f) (x y : ℝ) (hxy : x ≠ y) : 0 ≤ K` | g6 |
| | | `lip_mono` | `(K L : ℝ) (f : ℝ → ℝ) (h : Lip K f) (hKL : K ≤ L) : Lip L f` | g7 |
| | | `lip_add` | `(K L : ℝ) (f g : ℝ → ℝ) (hf : Lip K f) (hg : Lip L g) : Lip (K + L) (fun x => f x + g x)` | g8 |
| | | `lip_comp` | `(K L : ℝ) (f g : ℝ → ℝ) (hf : Lip K f) (hg : Lip L g) : Lip (L * K) (fun x => g (f x))` | g9 |
| | | `lip_uniform` | `(K : ℝ) (f : ℝ → ℝ) (h : Lip K f) : ∀ ε > 0, ∃ δ > 0, ∀ x y : ℝ, \|x - y\| < δ → \|f x - f y\| < ε` | g10 |
| | | your lemmas | anything you need, in the `helpers` region | optional |

Readings: `|x|` is the absolute value of `x` (typed with the bar key, `|`); `ε` and `δ` are read "epsilon" and "delta" (typed `\epsilon` and `\delta`).

Nested absolute values need parentheses. In `lip_abs`, once your definition is unfolded, one absolute value sits inside another, and the Infoview prints it as `||x| - |y||`. That text does not parse back. Lean reads two bars in a row, `||`, as one symbol (the "or" of two `Bool` values), so `show ||x| - |y|| ≤ …` stops with "unexpected token '||'". Spacing the bars apart does not help either: the bar of `|x|` must touch what it encloses, so `show | |x| - |y| | ≤ …` stops with "expected no space before", followed by errors that seem unrelated to the bars. Write the inner part in parentheses, `|(|x| - |y|)|`, for example `show |(|x| - |y|)| ≤ 1 * |x - y|`. It means the same thing, and Lean still prints it as `||x| - |y||`.

**Vocabulary.** Inside `Lip` you may write `|·|`, `+`, `-`, `*`, `≤`, `<`, `≠`, `=`, numerals and the logic of chapters 03 to 06 (the vocabulary entry `Real` also lets in the names under `Real.`). `line` and `square` are refused there, and so is Mathlib's own `LipschitzWith`.

**Imports.** The file imports `Mathlib.Basic.Real.Basic` and the tactics `linarith` (with `nlinarith`), `norm_num`, `positivity` and `ring`, and no other module. Library lemmas about absolute values are allowed by name: `abs_mul`, `abs_add_le` (the triangle inequality), `abs_nonneg`, `abs_sub_comm`, and the search tactics find the rest (replace each by the line it prints).

**Witnesses.** Hidden theorems apply `nonneg_of_lip`, `lip_mono`, `lip_add`, `lip_comp` and `lip_uniform` to `line` and the absolute value. You do not write them.

## What the grader checks

`./prove check D2-math` (or `./prove check --drill 2`) grades `SlopeBound.lean`. A pass means your proofs were checked by the kernel against the locked statements, and in detail: the eleven theorems are locked and `line` and `square` stay as given; no `sorry` remains and every proof stays within the standard axioms; `Lip` uses only the vocabulary above; the hidden witnesses hold; every tactic is within the drills policy (the Mastery math path); and the banned constructs of AUTHORING §7.9 are refused in your regions. The tactic policy and the banned-construct check are honour-system level; local runs are not a sandbox.

Before you start, the check reports `SlopeBound.lean` "in its starter state".

Done when: `./prove check D2-math` prints "goal met: pass".
