-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorOfSum
Lesson 04-03, the divisor of a sum. If a divides b and a divides c, then a divides b + c. The
proof works backward from the goal with the library's sum rule `Nat.dvd_add`. How many goals does
that step leave, and what are they called? Everything here is about `Nat` only.
-/
namespace DivisorOfSum

theorem dvd_sum (a b c : Nat) (hab : a ∣ b) (hac : a ∣ c) : a ∣ b + c := by
  apply Nat.dvd_add -- @at s1 -- @choice
  · exact hab -- @at s2 -- @safe
  · exact hac -- @at s3 -- @safe

end DivisorOfSum
