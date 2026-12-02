-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# LeftRightIff
Core exercise for lesson 30-02. Four facts about real numbers, each closed by one `exact` line
built from Mathlib names: one that adds a term on each side of an inequality, two that are iffs,
and one that turns two inequalities into an equation. The names are guessable; the side a term is
added on, and whether a name states an iff, are on the `#check` card. Each theorem is applied once
at the end, to show that its hypotheses can hold.
-/
namespace LeftRightIff

/-- Add `c` on the left and `d` on the right of both sides of `a ≤ b`. -/
theorem add_both_sides (a b c d : ℝ) (h : a ≤ b) : c + a + d ≤ c + b + d := by
  -- >>> GAP g1 (core): add `c` on the left and `d` on the right, in one `exact` line.
  exact add_le_add_left (add_le_add_right h c) d
  -- <<< GAP g1

/-- If `a` is at most `b`, then `a - b` is at most zero. -/
theorem diff_nonpos (a b : ℝ) (h : a ≤ b) : a - b ≤ 0 := by
  -- >>> GAP g2 (core): show the difference is at most zero, in one `exact` line.
  exact sub_nonpos.mpr h
  -- <<< GAP g2

/-- If the larger of `a` and `b` is at most `c`, then each of them is. -/
theorem both_below (a b c : ℝ) (h : max a b ≤ c) : a ≤ c ∧ b ≤ c := by
  -- >>> GAP g3 (core): split the bound on the max into two bounds, in one `exact` line.
  exact max_le_iff.mp h
  -- <<< GAP g3

/-- Two numbers, each at most the other, are equal. -/
theorem squeeze_eq (a b : ℝ) (hab : a ≤ b) (hba : b ≤ a) : a = b := by
  -- >>> GAP g4 (core): conclude the equation, in one `exact` line.
  exact le_antisymm hab hba
  -- <<< GAP g4

/-- `add_both_sides` applied to `0 ≤ 1`, with `0` added on each side. -/
theorem add_both_sides_witness : (0 : ℝ) + 0 + 0 ≤ 0 + 1 + 0 :=
  add_both_sides 0 1 0 0 zero_le_one

/-- `diff_nonpos` applied to `0 ≤ 1`. -/
theorem diff_nonpos_witness : (0 : ℝ) - 1 ≤ 0 :=
  diff_nonpos 0 1 zero_le_one

/-- `both_below` applied to `max 0 1 ≤ 1`. -/
theorem both_below_witness : (0 : ℝ) ≤ 1 ∧ (1 : ℝ) ≤ 1 :=
  both_below 0 1 1 (max_le zero_le_one (le_refl 1))

/-- `squeeze_eq` applied to `1 ≤ 1` twice. -/
theorem squeeze_eq_witness : (1 : ℝ) = 1 :=
  squeeze_eq 1 1 (le_refl 1) (le_refl 1)

end LeftRightIff
