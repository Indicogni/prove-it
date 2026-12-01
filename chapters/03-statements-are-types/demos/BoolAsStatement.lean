-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoolAsStatement
Lesson 03-01. What happens when a `Bool` stands where a statement is expected, and a statement
stands where a `Bool` is expected? The type ascription `(e : T)` asks Lean to read `e` as a `T`.
Each comment above a command is what Lean printed, locked in by `#guard_msgs`.
-/
namespace BoolAsStatement

/-- `isEven n` computes whether `n` is even: the answer is `true` or `false`. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

/-- info: isEven 4 = true : Prop -/
#guard_msgs in
#check (isEven 4 : Prop)

/-- A theorem whose statement is written as the `Bool` `isEven 4`. -/
theorem four_even : isEven 4 := by
  rfl

/-- info: BoolAsStatement.four_even : isEven 4 = true -/
#guard_msgs in
#check four_even

/-- info: decide (2 + 2 = 4) : Bool -/
#guard_msgs in
#check (2 + 2 = 4 : Bool)

/-- The Bool form of the claim `2 + 2 = 5`, closed with `rfl` this time. -/
theorem sum_not_five_by_rfl : decide (2 + 2 = 5) = false := by
  rfl

end BoolAsStatement
