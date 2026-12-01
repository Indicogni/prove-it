-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
The contract the course handed to a coding agent for the audit part of the essentials capstone.
A contract is a Lean file of statements with `sorry` in place of every body and proof: it says
what the agent must deliver, and nothing about how. The agent's reply is in
`capstones/essentials/impl/agent-handoff/`.

The request in words: turn a count of minutes since midnight into an hour and a minute on a
24-hour clock. The hour is below 24, the minute is below 60, and for every minute of one day the
hour and minute give the count back.
-/
namespace ClockContract

/-- Minutes since midnight, as (hour, minute) on a 24-hour clock. The agent writes the body. -/
def toClock (m : Nat) : Nat × Nat := sorry

theorem toClock_hour_lt (m : Nat) : (toClock m).1 < 24 := sorry

theorem toClock_minute_lt (m : Nat) : (toClock m).2 < 60 := sorry

theorem toClock_roundtrip (m : Nat) (hm : m < 1440) : 60 * (toClock m).1 + (toClock m).2 = m := sorry

end ClockContract
