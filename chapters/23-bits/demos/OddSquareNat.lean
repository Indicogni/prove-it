-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddSquareNat
Lesson 23-04, math lens: the square of an odd natural number leaves remainder 1 when divided by 8.
`bv_decide` proved the same claim for every 64-bit word (`demos/OddSquare.lean`). Does `omega`
prove it for every natural number?
-/
namespace OddSquareNat

theorem odd_sq_nat (n : Nat) (h : n % 2 = 1) : n * n % 8 = 1 := by
  omega

end OddSquareNat
