-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumToFrames
Lesson 01-00: `sumTo 3`, rewritten one step at a time until it is a number. Each
`example … := rfl` line asks Lean to confirm that two neighbouring frames are the same value.
Which step uses the definition of `sumTo`, and which steps are arithmetic? The file leaves out
how compiled code runs on a processor.
-/
namespace SumToFrames

/-- `sumTo n` is 0 + 1 + … + n. One line for 0, and one line for each number after it, which
uses the line before; chapter 02 teaches this way of writing a definition. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

example : sumTo 3 = 3 + sumTo 2 := rfl
example : 3 + sumTo 2 = 3 + (2 + sumTo 1) := rfl
example : 3 + (2 + sumTo 1) = 3 + (2 + (1 + sumTo 0)) := rfl
example : 3 + (2 + (1 + sumTo 0)) = 3 + (2 + (1 + 0)) := rfl
example : 3 + (2 + (1 + 0)) = 3 + (2 + 1) := rfl
example : 3 + (2 + 1) = 3 + 3 := rfl
example : 3 + 3 = 6 := rfl

/-- info: 6 -/
#guard_msgs in
#eval sumTo 3

#eval sumTo 3 -- @at sum3

end SumToFrames
