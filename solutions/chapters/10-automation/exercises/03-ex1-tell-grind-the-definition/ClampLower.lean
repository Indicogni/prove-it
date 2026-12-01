-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClampLower
Warm-up for lesson 10-03. The lower bound of the retry clamp: the clamped delay is never below
`minMs`, provided `minMs ≤ maxMs`. You prove it with `grind`, after giving `grind` what it needs.
-/
namespace ClampLower

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/-- The clamped delay is at least `minMs`. Without `hValid` it can fail: with `minMs` above
`maxMs`, a large `rawMs` is clamped down to `maxMs`, which is below `minMs`. -/
-- >>> GAP g1 (warm-up): one `grind` call that names the definition it must use.
theorem clampBackoffMs_ge_min (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs := by
  grind [clampBackoffMs]
-- <<< GAP g1

/-- Witness: the theorem applied to a raw delay of 1 ms, clamped into the range from 3 to 7 ms.
Its hypothesis `3 ≤ 7` holds, so the theorem is not vacuous there. -/
theorem clampBackoffMs_ge_min_witness : 3 ≤ clampBackoffMs 1 3 7 :=
  clampBackoffMs_ge_min 1 3 7 (by decide)

end ClampLower
