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
# MidpointBounds
Core for lesson 31-03. The midpoint of a range stays inside the range: once over the real
numbers, where `/` is exact, and once over the natural numbers, where `/` rounds down. Then two
facts about the half gap over the reals. Write every proof. The last three theorems apply yours
to numbers, to show that each hypothesis can hold.
-/
namespace MidpointBounds

/-- Over the real numbers, the mean of `lo` and `hi` lies between them. -/
theorem mid_between (lo hi : ℝ) (h : lo ≤ hi) :
    lo ≤ (lo + hi) / 2 ∧ (lo + hi) / 2 ≤ hi := by
  -- >>> GAP g1 (core): two inequalities about real numbers, each following from `h`.
  constructor
  · linarith
  · linarith
  -- <<< GAP g1

/-- Over the natural numbers, where `/` rounds down, the midpoint still lies between them. -/
theorem mid_between_nat (lo hi : ℕ) (h : lo ≤ hi) :
    lo ≤ (lo + hi) / 2 ∧ (lo + hi) / 2 ≤ hi := by
  -- >>> GAP g2 (core): the same claim about natural numbers.
  omega
  -- <<< GAP g2

/-- The distance from `lo` to the mean is half the gap. -/
theorem mid_dist (lo hi : ℝ) : (lo + hi) / 2 - lo = (hi - lo) / 2 := by
  -- >>> GAP g3 (core): an equation with no hypothesis.
  ring
  -- <<< GAP g3

/-- When the range is not empty, half the gap is positive. -/
theorem half_gap_pos (lo hi : ℝ) (h : lo < hi) : 0 < (hi - lo) / 2 := by
  -- >>> GAP g4 (core): a claim `0 < e`; `e` has a difference in it.
  positivity
  -- <<< GAP g4

/-- `mid_between` applied at `0` and `1`. -/
theorem mid_between_witness : (0 : ℝ) ≤ (0 + 1) / 2 ∧ ((0 : ℝ) + 1) / 2 ≤ 1 :=
  mid_between 0 1 (by norm_num)

/-- `mid_between_nat` applied at `3` and `8`. -/
theorem mid_between_nat_witness : 3 ≤ (3 + 8) / 2 ∧ (3 + 8) / 2 ≤ 8 :=
  mid_between_nat 3 8 (by norm_num)

/-- `half_gap_pos` applied at `3` and `8`. -/
theorem half_gap_pos_witness : (0 : ℝ) < (8 - 3) / 2 :=
  half_gap_pos 3 8 (by norm_num)

end MidpointBounds
