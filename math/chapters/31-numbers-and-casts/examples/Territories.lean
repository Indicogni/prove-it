-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite

/-!
# Territories
Six goals for lesson 31-03's Tactic Predictor. For each goal, which of `ring`, `linarith`,
`norm_num`, `positivity` and `omega` close it, which fail, and why? Each goal is closed by at
least one of them.
-/
namespace Territories

/-- The mean of two real numbers, `lo` and `hi` with `lo ≤ hi`: is it at least `lo`? -/
theorem lo_le_mean (lo hi : ℝ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  linarith -- @at t1

/-- One more factor of `x`: is `x ^ (n + 1)` equal to `x * x ^ n` for every `n`? -/
theorem pow_step (x : ℝ) (n : ℕ) : x ^ (n + 1) = x * x ^ n := by
  ring -- @at t2

/-- The midpoint a binary search probes, as natural numbers: is it at least `lo`? -/
theorem lo_le_midpoint (lo hi : ℕ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  omega -- @at t3

/-- A square plus one: is it positive for every real `x`? -/
theorem sq_add_one_pos (x : ℝ) : 0 < x ^ 2 + 1 := by
  positivity -- @at t4

/-- Two decimal facts at once, about real numbers: the tenths and the half. -/
theorem tenths_and_half : (0.1 + 0.2 : ℝ) = 0.3 ∧ (7 : ℝ) / 2 = 3.5 := by
  norm_num -- @at t5

/-- The mean of three real numbers, each at most `c`: is it at most `c`? -/
theorem mean_of_three_le (a b c : ℝ) (ha : a ≤ c) (hb : b ≤ c) : (a + b + c) / 3 ≤ c := by
  linarith -- @at t6

end Territories
