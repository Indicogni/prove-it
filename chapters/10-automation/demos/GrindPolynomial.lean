-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindPolynomial
Lesson 10-03 (and the `sumTo` preview of 10-05). Multiplying out a square is not linear
arithmetic. Which of `grind` and `omega` proves `(x + y) * (x + y) = x * x + 2 * x * y + y * y`?
-/
namespace GrindPolynomial

/-- The square of a sum, multiplied out. -/
theorem square_of_sum (x y : Nat) : (x + y) * (x + y) = x * x + 2 * x * y + y * y := by
  grind

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  b ≥ 0
  a ≥ 0
  a + b + c - d ≥ 1
where
 a := ↑x * ↑x
 b := ↑(2 * x) * ↑y
 c := ↑y * ↑y
 d := ↑(x + y) * ↑(x + y)
-/
#guard_msgs in
example (x y : Nat) : (x + y) * (x + y) = x * x + 2 * x * y + y * y := by
  omega

end GrindPolynomial
