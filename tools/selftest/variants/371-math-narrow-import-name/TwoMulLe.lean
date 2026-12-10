-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Basic.Real.Basic
/-!
# TwoMulLe
Selftest item in the math package: a Mathlib exercise graded end to end (the worker and the
clean grader run with the math package's search path).
-/
namespace TwoMulLe

-- >>> GAP g1 (core): expand the square in `h`, then compare.
theorem two_mul_le (a b : ℝ) (h : 0 ≤ (a - b) * (a - b)) : 2 * a * b ≤ a * a + b * b := by
  have e : (a - b) * (a - b) = a * a - 2 * a * b + b * b := by ring
  have _ := Finset.prod_range_succ
  linarith
-- <<< GAP g1

/-- The hypothesis of `two_mul_le` can be satisfied. -/
theorem hyps_sat : ∃ a b : ℝ, 0 ≤ (a - b) * (a - b) := ⟨0, 0, by norm_num⟩

end TwoMulLe
