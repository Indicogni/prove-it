-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.NormNum
/-!
# MeterReadings
Rep 14: casts. A water meter counts litres as natural numbers; the billing system works in integers
and the report in real numbers. Each theorem moves a fact across a cast `↑`, the function that
sends a number of one type to the same number in a larger one.
-/
namespace MeterReadings

/-- When the new reading is at least the old one, the litres used are the same number as an
integer. -/
theorem used_as_int (old new : ℕ) (h : old ≤ new) : ((new - old : ℕ) : ℤ) = (new : ℤ) - old := by
  -- >>> GAP g1 (rep): the cast of a subtraction needs `h`; push the cast inward.
  push_cast [h]
  rfl
  -- <<< GAP g1

/-- A reading below another as real numbers is below it as natural numbers. -/
theorem fewer_as_nat (a b : ℕ) (h : (a : ℝ) < b) : a < b := by
  -- >>> GAP g2 (rep): one tactic that removes the casts from `h` and closes the goal.
  exact_mod_cast h
  -- <<< GAP g2

/-- The mean of two readings, computed after the cast, is half of each reading added. -/
theorem mean_split (a b : ℕ) : ((a + b : ℕ) : ℝ) / 2 = (a : ℝ) / 2 + (b : ℝ) / 2 := by
  -- >>> GAP g3 (rep): push the cast inward, then split the fraction with one library lemma.
  push_cast
  exact add_div _ _ _
  -- <<< GAP g3

/-- `used_as_int` applies to readings 120 and 75. -/
theorem used_as_int_witness : ((120 - 75 : ℕ) : ℤ) = (120 : ℤ) - 75 :=
  used_as_int 75 120 (by norm_num)

/-- `fewer_as_nat` applies to readings 3 and 8. -/
theorem fewer_as_nat_witness : 3 < 8 := fewer_as_nat 3 8 (by norm_num)

end MeterReadings
