-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.IntervalCases
/-!
# SquaresModThree
Warm-up for lesson 33-04. A worked proof, the last digit, is supplied as a model: bound the
remainder, record how the remainder of the square depends on it, split on the remainder's values,
and finish every case. Adapt it to division by 3. Natural numbers only.
-/
namespace SquaresModThree

/-- A model to adapt: no square ends in 7. -/
theorem sq_last_digit_ne_seven (n : ℕ) : n ^ 2 % 10 ≠ 7 := by
  have h : n % 10 < 10 := Nat.mod_lt n (by norm_num)
  have hp := Nat.pow_mod n 2 10
  interval_cases hr : n % 10 <;> omega

/-- The square of every natural number leaves remainder 0 or 1 on division by 3. -/
theorem sq_mod_three (n : ℕ) : n ^ 2 % 3 = 0 ∨ n ^ 2 % 3 = 1 := by
  -- >>> GAP g1 (warm-up): adapt the model; division by 3 leaves three remainders.
  have h : n % 3 < 3 := Nat.mod_lt n (by norm_num)
  have hp := Nat.pow_mod n 2 3
  interval_cases hr : n % 3 <;> omega
  -- <<< GAP g1

end SquaresModThree
