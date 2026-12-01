-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoSumsPlan
A product of two sums set equal to its four products, and a first rewrite chosen differently:
`Nat.mul_add`, the rule for a product whose right factor is a sum. Both factors here are sums.
Which one does the rule spread, and what is the left side afterwards? The proof stops there with
`sorry`; this file proves nothing.
-/
namespace TwoSumsPlan

theorem plan_mul_add_first (a b c d : Nat) :
    (a + b) * (c + d) = a * c + a * d + (b * c + b * d) := by
  rw [Nat.mul_add] -- @at p1
  sorry

end TwoSumsPlan
