-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WordTwo
Lesson 23-04. Half a word, read as a natural number, is half the number. After the rewrite with
`UInt64.toNat_div`, look at the divisor in the goal: is it the number 2, or something `omega`
would have to compute? What does the next line add?
-/
namespace WordTwo

theorem half_toNat (x : UInt64) : (x / 2).toNat = x.toNat / 2 := by
  rw [UInt64.toNat_div] -- @at w1
  have h2 : (2 : UInt64).toNat = 2 := by decide -- @at w2
  rw [h2] -- @at w3

end WordTwo
