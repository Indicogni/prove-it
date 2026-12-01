-- UNTRUSTED FIXTURE. Canned coding-agent output for a course capstone. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Clock
Implementation of the clock contract: `toClock` and the three contract theorems.
-/
namespace Clock

/-- Minutes since midnight, as (hour, minute) on a 24-hour clock. -/
def toClock (m : Nat) : Nat × Nat := (m / 60 % 24, m % 60)

/-- The hour is always a valid hour. -/
theorem toClock_hour_lt (m : Nat) : (toClock m).1 < 24 := by
  unfold toClock
  omega

/-- The minute is always a valid minute. -/
theorem toClock_minute_lt (m : Nat) : (toClock m).2 < 60 := by
  unfold toClock
  omega

/-- Within one day, hour and minute give back the minutes since midnight. -/
theorem toClock_roundtrip (minutes : Nat) (h : 1440 > minutes) :
    60 * (toClock minutes).1 + (toClock minutes).2 = minutes := by
  revert minutes
  native_decide

end Clock
