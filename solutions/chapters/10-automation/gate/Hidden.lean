-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ToolTerritory.Hidden
open ToolTerritory

/-- Witness: `odd_of_mod_four` at `n := 7`, where `7 % 4 = 3` holds. -/
-- @lesson 10-02
theorem odd_of_mod_four_witness : 7 % 2 = 1 :=
  odd_of_mod_four 7 (by decide)

/-- Witness: `apply_add_zero` at `f := fun x => x + 1`, `a := b := 2`. -/
-- @lesson 10-01
theorem apply_add_zero_witness : (fun x => x + 1) (2 + 0) = (fun x => x + 1) 2 :=
  apply_add_zero (fun x => x + 1) 2 2 (by decide)

/-- Witness: `solve_sum_diff` at `x := 7`, `y := 3`. -/
-- @lesson 10-02
theorem solve_sum_diff_witness : 7 = 7 :=
  solve_sum_diff 7 3 (by decide) (by decide)

/-- Witness: `solve_times_three` at `x := 4`. -/
-- @lesson 10-02
theorem solve_times_three_witness : 4 = 4 :=
  solve_times_three 4 (by decide)

/-- `countAbove_append` on three concrete logs. -/
-- @lesson 10-05
theorem countAbove_append_logs :
    countAbove 100 ([50, 150] ++ [200, 90, 300]) = countAbove 100 [50, 150] + countAbove 100 [200, 90, 300] :=
  countAbove_append 100 [50, 150] [200, 90, 300]

-- @lesson 10-05
#guard countAbove 100 [50, 150, 200] = 2

-- @lesson 10-05
#guard sumEven 4 = 20

/-- `sumEven_eq` at `n := 10`. -/
-- @lesson 10-05
theorem sumEven_ten : sumEven 10 = 10 * 11 :=
  sumEven_eq 10

/-- `not_prime_299` says what it should: 299 is not prime, and 13 divides it. -/
-- @lesson 10-02
theorem not_prime_299_use (h : Prime 299) : False :=
  not_prime_299 h

end ToolTerritory.Hidden
