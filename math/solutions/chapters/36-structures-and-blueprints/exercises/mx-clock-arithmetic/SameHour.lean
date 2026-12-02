-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.ZMod.Basic

/-!
# SameHour
Mixed item 36-mx. Two integers, read on a 12-hour clock, show the same hour. When does that
happen, in terms of the integers themselves? The statement reads both integers in `ZMod 12`; it
says nothing about clocks with another number of hours.
-/
namespace SameHour

/-- Two integers show the same hour on a 12-hour clock exactly when 12 divides their
difference. -/
theorem same_hour (m n : ℤ) : (m : ZMod 12) = (n : ZMod 12) ↔ (12 : ℤ) ∣ n - m := by
  -- >>> GAP g1 (mixed): prove it for every pair of integers.
  rw [eq_comm, ← sub_eq_zero, ← Int.cast_sub]
  exact ZMod.intCast_zmod_eq_zero_iff_dvd (n - m) 12
  -- <<< GAP g1

/-- One hour before midnight and 23 o'clock are the same hour. -/
theorem minus_one_is_twenty_three : ((-1 : ℤ) : ZMod 12) = ((23 : ℤ) : ZMod 12) := by
  -- >>> GAP g2 (mixed): use `same_hour`.
  rw [same_hour]
  omega
  -- <<< GAP g2

end SameHour
