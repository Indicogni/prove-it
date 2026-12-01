-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NextBackoff
Core exercise (code lens) for lesson 10-03. The retry policy computes its next delay by doubling
the previous one, adding 10 ms and clamping the result. The bounds of the clamp are proved for
you, by cases and `omega`. You prove a changed statement about the next delay, with `grind`: it
never falls below the previous delay while that delay is within the maximum.
-/
namespace NextBackoff

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/-- The next delay: double the previous one, add 10 ms, and clamp. It models one step of the
schedule, not the waiting itself. -/
def nextBackoffMs (prevMs minMs maxMs : Nat) : Nat :=
  clampBackoffMs (prevMs * 2 + 10) minMs maxMs

-- Optional: lemmas of your own, tagged `@[grind]` if you want `grind` to use them.
-- >>> GAP helpers (core): optional lemmas for `grind`; you may leave this region empty.
-- <<< GAP helpers

/-- Worked for you: the clamped delay lies between `minMs` and `maxMs`, provided
`minMs ≤ maxMs`. One goal per case of the definition, each closed by `omega`. -/
theorem clampBackoffMs_in_bounds (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs ∧ clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  fun_cases clampBackoffMs rawMs minMs maxMs <;> omega

/-- The changed statement: the next delay is never shorter than the previous one, as long as
the previous one is within the maximum. -/
-- >>> GAP g1 (core): prove it with `grind`, told every definition it needs.
theorem nextBackoffMs_ge_prev (prevMs minMs maxMs : Nat) (h : prevMs ≤ maxMs) :
    prevMs ≤ nextBackoffMs prevMs minMs maxMs := by
  grind [nextBackoffMs, clampBackoffMs]
-- <<< GAP g1

/-- Witness: the theorem applied to a previous delay of 100 ms, with the range from 50 to
1000 ms. Its hypothesis `100 ≤ 1000` holds, so the theorem is not vacuous there. -/
theorem nextBackoffMs_ge_prev_witness : 100 ≤ nextBackoffMs 100 50 1000 :=
  nextBackoffMs_ge_prev 100 50 1000 (by decide)

end NextBackoff
