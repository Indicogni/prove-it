-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TrySuggestions
Lesson 10-04. `try?` runs a list of automation tactics on the goal and prints the ones that
closed it. Every suggestion below works; several use syntax this course has not taught, and the
suggestions differ in how much they tell a reader. `#guard_msgs` pins each list.
-/
namespace TrySuggestions

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/--
info: Try these:
  [apply] grind [= clampBackoffMs]
  [apply] grind only [clampBackoffMs, #5cb9, #99a5]
  [apply] grind only [clampBackoffMs]
  [apply] grind =>
    instantiate only [clampBackoffMs]
    cases #5cb9 <;> cases #99a5
-/
#guard_msgs in
example (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  try?

/--
info: Try these:
  [apply] simp +arith
  [apply] simp +arith only [List.length_append]
  [apply] grind
  [apply] grind only [= List.length_append]
  [apply] grind => instantiate only [= List.length_append]
-/
#guard_msgs in
example (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  try?

/--
info: Try these:
  [apply] grind
  [apply] grind only
-/
#guard_msgs in
example (n : Nat) : 2 * n ≠ 7 := by
  try?

/-- The third clamp suggestion, accepted as it was printed. -/
theorem clampBackoffMs_le_max (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind only [clampBackoffMs]

/-- The second goal, closed with tactics from lessons 10-01 and 07-05 instead. -/
theorem length_append_comm (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  simp only [List.length_append]
  omega

end TrySuggestions
