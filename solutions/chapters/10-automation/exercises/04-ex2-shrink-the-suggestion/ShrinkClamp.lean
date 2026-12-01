-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShrinkClamp
Core exercise (code lens) for lesson 10-04: shrink a suggestion. The retry policy's clamp, with
its upper bound proved by a call pasted from `try?`'s list as it was printed, and the next delay
of the schedule, `nextBackoffMs`, whose lower bound is left for you. It leaves out the waiting.
-/
namespace ShrinkClamp

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/-- The next delay: double the previous one, add 10 ms, and clamp. -/
def nextBackoffMs (prevMs minMs maxMs : Nat) : Nat :=
  clampBackoffMs (prevMs * 2 + 10) minMs maxMs

/-- The clamp's upper bound, proved by the first call `try?` printed for it, pasted as it was. -/
theorem clampBackoffMs_le_max (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind [= clampBackoffMs]

/-- The next delay is at least `minMs`, provided `minMs ≤ maxMs`. -/
theorem nextBackoffMs_ge_min (prevMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ nextBackoffMs prevMs minMs maxMs := by
  -- >>> GAP g1 (core): the smallest call that closes the goal and names what the proof needs.
  grind only [nextBackoffMs, clampBackoffMs]
  -- <<< GAP g1

/-- Witness: `nextBackoffMs_ge_min` after a previous delay of 0 ms, between 20 and 50 ms;
`20 ≤ 50` by `decide`. -/
theorem nextBackoffMs_ge_min_witness : 20 ≤ nextBackoffMs 0 20 50 :=
  nextBackoffMs_ge_min 0 20 50 (by decide)

end ShrinkClamp
