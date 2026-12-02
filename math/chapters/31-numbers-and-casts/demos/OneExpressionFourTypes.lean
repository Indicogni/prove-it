-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# OneExpressionFourTypes
Lesson 31-01: the same divisions and subtractions evaluated at `ℕ`, `ℤ` and `ℚ`, then
`0.1 + 0.2` in `Float` and in `ℚ`, and last a division of integers by a negative number.
-/
namespace OneExpressionFourTypes

/-- info: 3 -/
#guard_msgs in
#eval (7 / 2 : ℕ)

/-- info: 3 -/
#guard_msgs in
#eval (7 / 2 : ℤ)

/-- info: 7 / 2 -/
#guard_msgs in
#eval (7 / 2 : ℚ)

/-- info: -4 -/
#guard_msgs in
#eval (-7 / 2 : ℤ)

/-- info: 1 -/
#guard_msgs in
#eval (-7 % 2 : ℤ)

/-- info: 0 -/
#guard_msgs in
#eval (2 - 3 : ℕ)

/-- info: -1 -/
#guard_msgs in
#eval (2 - 3 : ℤ)

/-- info: -1 -/
#guard_msgs in
#eval (2 - 3 : ℚ)

/-- info: 0.300000 -/
#guard_msgs in
#eval (0.1 + 0.2 : Float)

/-- info: false -/
#guard_msgs in
#eval (0.1 + 0.2 : Float) == 0.3

/-- info: 3 / 10 -/
#guard_msgs in
#eval (0.1 + 0.2 : ℚ)

/-- info: true -/
#guard_msgs in
#eval (0.1 + 0.2 : ℚ) == 0.3

-- A negative divisor: what are the quotient and the remainder now?
#eval (7 / -2 : ℤ) -- @at d1

#eval (7 % -2 : ℤ) -- @at d2

end OneExpressionFourTypes
