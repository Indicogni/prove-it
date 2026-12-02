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
# ClassicInequalities
Stretch for lesson 31-05. Two classical inequalities over ℝ: the Cauchy–Schwarz inequality for two
pairs of numbers, and "the harmonic mean is at most the arithmetic mean" for two positive numbers.
`hm_le_am` is applied once at the end, to show that its hypotheses can hold together.
-/
namespace ClassicInequalities

/-- Cauchy–Schwarz in two dimensions. -/
theorem cauchy_two (a b c d : ℝ) :
    (a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2) := by
  -- >>> GAP g1 (stretch): a blank proof.
  nlinarith [sq_nonneg (a * d - b * c)]
  -- <<< GAP g1

/-- The harmonic mean of two positive numbers is at most their arithmetic mean. -/
theorem hm_le_am (x y : ℝ) (hx : 0 < x) (hy : 0 < y) : 2 / (1 / x + 1 / y) ≤ (x + y) / 2 := by
  -- >>> GAP g2 (stretch): a blank proof.
  rw [div_le_div_iff₀ (by positivity) (by norm_num)]
  field_simp
  nlinarith [sq_nonneg (x - y)]
  -- <<< GAP g2

/-- `hm_le_am` applied to 1 and 2. -/
theorem hm_le_am_witness : 2 / (1 / (1 : ℝ) + 1 / 2) ≤ (1 + 2) / 2 :=
  hm_le_am 1 2 (by norm_num) (by norm_num)

end ClassicInequalities
