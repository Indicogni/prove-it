-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace LemmaHuntTwin.Hidden
open LemmaHuntTwin

/-- Witness: `quotient_positive` at `a := 1`, `b := 2`. -/
-- @lesson 30-02
theorem quotient_positive_witness : 0 < (1 : ℝ) / 2 :=
  quotient_positive 1 2 one_pos two_pos

/-- `triangle_with_square` at `m := 2`, `x := -3`. -/
-- @lesson 30-05
theorem triangle_with_square_use :
    |(-3 : ℝ) + (((2 : ℕ) ^ 2 : ℕ) : ℝ)| ≤ |(-3 : ℝ)| + |((2 : ℕ) : ℝ) ^ 2| :=
  triangle_with_square 2 (-3)

/-- Witness: `lt_quotient_iff` at `a := 1`, `b := 4`, `c := 2`. -/
-- @lesson 30-02
theorem lt_quotient_iff_witness : (1 : ℝ) < 4 / 2 ↔ 1 * 2 < (4 : ℝ) :=
  lt_quotient_iff 1 4 2 two_pos

/-- Witness: `lt_of_negative_gap` at `a := 1`, `b := 2`, where `1 - 2 < 0` holds. -/
-- @lesson 30-02
theorem lt_of_negative_gap_witness : (1 : ℝ) < 2 :=
  lt_of_negative_gap 1 2 (sub_neg.mpr one_lt_two)

/-- Witness: `scale_swapped_keeps_le` at `a := 2`, `b := 1`, `c := 2`. -/
-- @lesson 30-03
theorem scale_swapped_keeps_le_witness : (1 : ℝ) * 2 ≤ 2 * 2 :=
  scale_swapped_keeps_le 2 1 2 one_le_two zero_le_two

/-- Witness: `one_below_prime` at `p := 2`, the smallest prime. -/
-- @lesson 30-05
theorem one_below_prime_witness : 1 ∈ Finset.range 2 :=
  one_below_prime 2 Nat.prime_two

/-- Witness: `power_grows` at `a := 2`, `m := 1`, `n := 3`. -/
-- @lesson 30-03
theorem power_grows_witness : (2 : ℝ) ^ 1 < 2 ^ 3 :=
  power_grows 2 1 3 one_lt_two (by decide)

/-- `abs_of_product` at `a := -2`, `b := 3`. -/
-- @lesson 30-03
theorem abs_of_product_use : |(-2 : ℝ) * 3| = |(-2 : ℝ)| * |(3 : ℝ)| :=
  abs_of_product (-2) 3

end LemmaHuntTwin.Hidden
