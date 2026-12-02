-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorOfSumIff
Lesson 05-04's math example, "the divisor of a sum": when `d` divides `a`, it divides `b` exactly
when it divides `a + b`. Both directions start the same way, so `constructor <;> intro h` sets up
both goals at once (`dvd_iff_dvd_add`); `dvd_iff_dvd_add'` does the same work with `all_goals` and
closes each goal with `next`. The library facts are `Nat.dvd_add` and `Nat.dvd_add_right`, whose
card is pinned here.
-/
namespace DivisorOfSumIff

/-- info: Nat.dvd_add_right {a b c : Nat} (h : a ∣ b) : a ∣ b + c ↔ a ∣ c -/
#guard_msgs in
#check Nat.dvd_add_right

/-- A divisor of `a` divides `b` exactly when it divides `a + b`. -/
theorem dvd_iff_dvd_add (d a b : Nat) (hda : d ∣ a) : d ∣ b ↔ d ∣ a + b := by
  constructor <;> intro h -- @at s1 -- @safe
  · exact Nat.dvd_add hda h -- @at s2 -- @safe
  · exact (Nat.dvd_add_right hda).mp h -- @at s3 -- @safe

/-- The same theorem, with the setup run on every goal by `all_goals` and each goal taken by `next`. -/
theorem dvd_iff_dvd_add' (d a b : Nat) (hda : d ∣ a) : d ∣ b ↔ d ∣ a + b := by
  constructor -- @at t1 -- @safe
  all_goals intro h -- @at t2 -- @safe
  next => exact Nat.dvd_add hda h -- @at t3 -- @safe
  next => exact (Nat.dvd_add_right hda).mp h -- @at t4 -- @safe

end DivisorOfSumIff
