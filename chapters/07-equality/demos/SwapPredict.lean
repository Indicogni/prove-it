-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwapPredict
Lesson 07-05's Tactic Predictor. One goal, `x * y = y * x`, the product of two unknowns written
in both orders. Which of the candidate moves at anchor `w1` closes it: the arithmetic closer
`omega`, a computation with `rfl`, or a rewrite with the library's law that multiplication
commutes?
-/
namespace SwapPredict

theorem swap_product (x y : Nat) : x * y = y * x := by
  rw [Nat.mul_comm] -- @at w1 -- @safe

end SwapPredict
