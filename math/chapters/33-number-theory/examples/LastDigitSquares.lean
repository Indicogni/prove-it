-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# LastDigitSquares
Lesson 33-04's last digit. The last digit of a natural number is its remainder on division by 10.
Can a square end in 7? The proof first records two facts, then asks Lean for one case per possible
last digit. How many cases does it make, and what is left to prove in each one?
-/
namespace LastDigitSquares

/-- No square ends in 7. -/
theorem sq_last_digit_ne_seven (n : ℕ) : n ^ 2 % 10 ≠ 7 := by
  have h : n % 10 < 10 := Nat.mod_lt n (by norm_num) -- @at s1 -- @safe
  have hp := Nat.pow_mod n 2 10 -- @at s2 -- @safe
  interval_cases hr : n % 10 -- @at s3 -- @safe
  · omega -- @at s4 -- @safe
  all_goals omega -- @at s5 -- @safe

end LastDigitSquares
