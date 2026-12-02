-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GuessCheckUse
Warm-up for lesson 30-02. Three facts about real numbers that Mathlib states once, for every
ordered type of numbers. For each one: guess the name from the conclusion, `#check` your guess,
then close the goal with one `exact` line. The two theorems with hypotheses are applied once at
the end, to show that their hypotheses can hold together.
-/
namespace GuessCheckUse

/-- A product of two nonnegative numbers is nonnegative. -/
theorem nonneg_product (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := by
  -- >>> GAP g1 (warm-up): show the product is at least zero, in one `exact` line.
  exact mul_nonneg ha hb
  -- <<< GAP g1

/-- A positive number plus a nonnegative number is positive. -/
theorem pos_sum (a b : ℝ) (ha : 0 < a) (hb : 0 ≤ b) : 0 < a + b := by
  -- >>> GAP g2 (warm-up): show the sum is positive, in one `exact` line.
  exact add_pos_of_pos_of_nonneg ha hb
  -- <<< GAP g2

/-- Each of two numbers is at most the larger of the two; here, the first one. -/
theorem below_max (a b : ℝ) : a ≤ max a b := by
  -- >>> GAP g3 (warm-up): bound `a` by the larger of the two numbers, in one `exact` line.
  exact le_max_left a b
  -- <<< GAP g3

/-- `nonneg_product` applied at `0` and `1`. -/
theorem nonneg_product_witness : (0 : ℝ) ≤ 0 * 1 :=
  nonneg_product 0 1 (le_refl 0) zero_le_one

/-- `pos_sum` applied at `1` and `0`. -/
theorem pos_sum_witness : (0 : ℝ) < 1 + 0 :=
  pos_sum 1 0 zero_lt_one (le_refl 0)

end GuessCheckUse
