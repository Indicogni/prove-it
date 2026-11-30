-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MutualDivisors
Lesson 05-04's math example, "the mutual divisors": two natural numbers that divide each other
divide the same numbers. Both directions have the same shape, so `constructor <;> intro h` sets
up both goals at once (`dvd_iff_of_mutual`); `dvd_iff_of_mutual'` does the same work with
`all_goals` and closes each goal with `next`. The only library fact used is `Nat.dvd_trans`. The
file does not prove that such numbers are equal, though for `Nat` they are.
-/
namespace MutualDivisors

/-- Numbers that divide each other divide the same numbers. -/
theorem dvd_iff_of_mutual (a b c : Nat) (hab : a ∣ b) (hba : b ∣ a) : a ∣ c ↔ b ∣ c := by
  constructor <;> intro h -- @at s1 -- @safe
  · exact Nat.dvd_trans hba h -- @at s2 -- @safe
  · exact Nat.dvd_trans hab h -- @at s3 -- @safe

/-- The same theorem, with the setup run on every goal by `all_goals` and each goal taken by `next`. -/
theorem dvd_iff_of_mutual' (a b c : Nat) (hab : a ∣ b) (hba : b ∣ a) : a ∣ c ↔ b ∣ c := by
  constructor -- @at t1 -- @safe
  all_goals intro h -- @at t2 -- @safe
  next => exact Nat.dvd_trans hba h -- @at t3 -- @safe
  next => exact Nat.dvd_trans hab h -- @at t4 -- @safe

end MutualDivisors
