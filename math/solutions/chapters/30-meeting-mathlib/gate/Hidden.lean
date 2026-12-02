-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace LemmaHunt.Hidden
open LemmaHunt

/-- Witness: `inverse_positive` at `x := 2`, where `0 < 2` holds. -/
-- @lesson 30-02
theorem inverse_positive_witness : 0 < (2 : ℝ)⁻¹ :=
  inverse_positive 2 two_pos

/-- `distance_symm` at `x := 1`, `y := 4`. -/
-- @lesson 30-03
theorem distance_symm_use : |(1 : ℝ) - 4| = |(4 : ℝ) - 1| :=
  distance_symm 1 4

/-- Witness: `divide_keeps_lt` at `a := 1`, `b := 2`, `c := 2`. -/
-- @lesson 30-03
theorem divide_keeps_lt_witness : (1 : ℝ) / 2 < 2 / 2 :=
  divide_keeps_lt 1 2 2 one_lt_two two_pos

/-- Witness: `lt_of_positive_gap` at `a := 2`, `b := 1`, where `0 < 2 - 1` holds. -/
-- @lesson 30-02
theorem lt_of_positive_gap_witness : (1 : ℝ) < 2 :=
  lt_of_positive_gap 2 1 (sub_pos.mpr one_lt_two)

/-- Witness: `scale_keeps_le` at `a := 2`, `b := 1`, `c := 2`. -/
-- @lesson 30-03
theorem scale_keeps_le_witness : (2 : ℝ) * 1 ≤ 2 * 2 :=
  scale_keeps_le 2 1 2 one_le_two zero_le_two

/-- Witness: `prime_not_below_two` at `p := 2`, the smallest prime. -/
-- @lesson 30-05
theorem prime_not_below_two_witness : 2 ∉ Finset.range 2 :=
  prime_not_below_two 2 Nat.prime_two

/-- `prime_not_below_two` at `p := 7`. -/
-- @lesson 30-05
theorem prime_not_below_two_seven : 7 ∉ Finset.range 2 :=
  prime_not_below_two 7 (by decide)

/-- `cast_sum_square_le` at `m := 1`, `n := 2`. -/
-- @lesson 30-05
theorem cast_sum_square_le_use :
    (((1 + 2) ^ 2 : ℕ) : ℝ) ≤ 2 * (((1 : ℕ) : ℝ) ^ 2 + ((2 : ℕ) : ℝ) ^ 2) :=
  cast_sum_square_le 1 2

/-- `difference_of_squares` at `a := 5`, `b := 2`. -/
-- @lesson 30-02
theorem difference_of_squares_use :
    ((5 : ℝ) + 2) * (5 - 2) = 5 ^ 2 - 2 ^ 2 :=
  difference_of_squares 5 2

end LemmaHunt.Hidden
