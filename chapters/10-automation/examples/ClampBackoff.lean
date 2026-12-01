-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClampBackoff
Lesson 10-03's worked example. The clamp of the retry policy, and its bounds proved twice:
once by splitting the definition into its cases and closing each case with `omega`, once with a
single `grind` call. Step through both. The first proof shows you three cases; the second shows
you none. What did `grind` have to be told to do the same work?
-/
namespace ClampBackoff

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/-- The clamped delay lies between `minMs` and `maxMs`, provided `minMs ≤ maxMs`.
By cases on the definition: how many goals does `fun_cases` leave, and what does each one know? -/
theorem clampBackoffMs_in_bounds (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs ∧ clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  fun_cases clampBackoffMs rawMs minMs maxMs -- @at c1
  · omega -- @at c2
  · omega -- @at c3
  · omega -- @at c4

/-- The same statement in one call. Which part of the call is doing the work of `fun_cases`? -/
theorem clampBackoffMs_in_bounds_grind (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs ∧ clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind [clampBackoffMs] -- @at g1

end ClampBackoff
