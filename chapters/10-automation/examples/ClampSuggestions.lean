-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClampSuggestions
Lesson 10-04's worked example: three goals, each closed here by one call. `try?` prints a list of
calls for each of them. For each goal, which calls close it, which would your course's checker
accept, and which one would you keep?
-/
namespace ClampSuggestions

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/-- The clamped delay is at most `maxMs`, provided `minMs ≤ maxMs`. Which calls close this
goal, and which of them names what the proof needs? -/
theorem clampBackoffMs_le_max (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind only [clampBackoffMs] -- @at u1

/-- The length of `xs ++ ys`, with the two lengths added in the other order. Which closers see
through `++`, and which leave something behind? -/
theorem length_append_comm (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  grind -- @at l1

/-- Twice a number is never 7. Which closers accept a goal with a variable in it? -/
theorem two_mul_ne_seven (n : Nat) : 2 * n ≠ 7 := by
  omega -- @at p1

end ClampSuggestions
