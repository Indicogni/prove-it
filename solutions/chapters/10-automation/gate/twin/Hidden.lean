-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ToolTerritoryTwin.Hidden
open ToolTerritoryTwin

/-- Witness: `mod_four_of_mod_eight` at `n := 14`, where `14 % 8 = 6` holds. -/
-- @lesson 10-02
theorem mod_four_of_mod_eight_witness : 14 % 4 = 2 :=
  mod_four_of_mod_eight 14 (by decide)

/-- Witness: `apply_zero_add` at `g := fun x => x * 2`, `a := b := 3`. -/
-- @lesson 10-01
theorem apply_zero_add_witness : (fun x => x * 2) (0 + 3) = (fun x => x * 2) 3 :=
  apply_zero_add (fun x => x * 2) 3 3 (by decide)

/-- Witness: `solve_stock_split` at `x := 7`, `y := 5`. -/
-- @lesson 10-02
theorem solve_stock_split_witness : 7 = 7 :=
  solve_stock_split 7 5 (by decide) (by decide)

/-- Witness: `solve_times_four` at `x := 5`. -/
-- @lesson 10-02
theorem solve_times_four_witness : 5 = 5 :=
  solve_times_four 5 (by decide)

/-- `countBelow_append` on two concrete shelves. -/
-- @lesson 10-05
theorem countBelow_append_shelves :
    countBelow 10 ([4, 25] ++ [3, 12, 9]) = countBelow 10 [4, 25] + countBelow 10 [3, 12, 9] :=
  countBelow_append 10 [4, 25] [3, 12, 9]

-- @lesson 10-05
#guard countBelow 10 [4, 25, 3] = 2

-- @lesson 10-05
#guard sumThrees 4 = 30

/-- `two_mul_sumThrees` at `n := 10`. -/
-- @lesson 10-05
theorem sumThrees_ten : 2 * sumThrees 10 = 3 * 10 * 11 :=
  two_mul_sumThrees 10

/-- `not_prime_323` says what it should: assuming 323 is prime leads to `False`. -/
-- @lesson 10-02
theorem not_prime_323_use (h : Prime 323) : False :=
  not_prime_323 h

end ToolTerritoryTwin.Hidden
