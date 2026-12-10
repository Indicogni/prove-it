-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DvdTactic.Hidden

-- @lesson 44-03
/-- The divisor is an expression, not a variable. -/
theorem succ_dvd (n : Nat) : (n + 1) ∣ (n + 1) * (n + 2) := by
  dvd_close

-- @lesson 44-03
/-- The divisor is itself a product. -/
theorem prod_dvd (a b c : Nat) : a * b ∣ a * b * c := by
  dvd_close

-- @lesson 44-03
/-- The other factor is a sum. -/
theorem two_dvd_double (a b : Nat) : 2 ∣ 2 * (a + b) := by
  dvd_close

-- @lesson 44-03
/-- True, but not of the shape the tactic reads: it must refuse on its own line. -/
theorem refuses_other_side (a c : Nat) (h : a ∣ c * a) : a ∣ c * a := by
  fail_if_success dvd_close
  exact h

end DvdTactic.Hidden
