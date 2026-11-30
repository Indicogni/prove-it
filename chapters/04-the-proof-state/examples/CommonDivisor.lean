-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CommonDivisor
A common divisor of `b` and `c` is a number that divides both, so "a is a common divisor of b and
c" is a conjunction, `a ∣ b ∧ a ∣ c` (`∣` is read "divides"). Here `a` divides `b`, and `b`
divides `c`. After `constructor`, are the two goals equally hard? The statement is about `Nat`
only.
-/
namespace CommonDivisor

theorem common_divisor (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ b ∧ a ∣ c := by
  constructor -- @at c1 -- @safe
  · exact hab -- @at c2 -- @safe
  · exact Nat.dvd_trans hab hbc -- @at c3 -- @safe

end CommonDivisor
