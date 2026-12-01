-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpDecidesIf
Lesson 10-01. A goal holds an `if` whose condition compares two numerals. What does a bare `simp`
do with the condition, and with the `if`? `simp?` names the two steps it took.
-/
namespace SimpDecidesIf

/-- The `if` asks whether `2 < 5`. What is left after `simp`? -/
theorem picks_branch (f : Nat → Nat) (h : f 7 = 0) : (if 2 < 5 then f 7 else f 9) = 0 := by
  simp -- @at i1
  exact h

/-- Now the condition is `8 < 5`. Which branch is left? -/
theorem picks_else (f : Nat → Nat) (h : f 9 = 0) : (if 8 < 5 then f 7 else f 9) = 0 := by
  simp -- @at i2
  exact h

/--
info: Try this:
  [apply] simp only [Nat.reduceLT, ↓reduceIte]
-/
#guard_msgs in
example (f : Nat → Nat) (h : f 7 = 0) : (if 2 < 5 then f 7 else f 9) = 0 := by
  simp?
  exact h

end SimpDecidesIf
