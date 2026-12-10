-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DvdClose.Hidden

-- @lesson 43-03
/-- Three summands: a multiple, a multiple written backwards, a numeral. -/
theorem three_dvd_sum (x y : Nat) : 3 ∣ 3 * x + y * 3 + 6 := by
  dvd_close

-- @lesson 43-03
/-- A multiple and a numeral. -/
theorem seven_dvd_sum (a : Nat) : 7 ∣ 7 * a + 14 := by
  dvd_close

-- @lesson 43-03
/-- Multiples of a multiple of 2, and the divisor itself. -/
theorem two_dvd_sum (a b : Nat) : 2 ∣ 4 * a + b * 2 + 2 := by
  dvd_close

-- @lesson 43-03
/-- Four summands, so the sum is split three times. -/
theorem five_dvd_long (a b c : Nat) : 5 ∣ 5 * a + 10 * b + c * 5 + 25 := by
  dvd_close

end DvdClose.Hidden
