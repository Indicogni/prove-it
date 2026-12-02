-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoSums
Stretch item for chapter 07 (lesson 07-05). First, a product of two sums multiplied out over
`Nat`; then that theorem used as the reason for one link of a second calculation, the product of
two consecutive numbers after `n`. Each chain is yours: its middle line and its reasons. Nothing
here is about `Int` or real numbers.
-/
namespace TwoSums

/-- Every term of the first sum times every term of the second. -/
theorem two_sums (a b c d : Nat) : (a + b) * (c + d) = a * c + a * d + (b * c + b * d) := by
  -- >>> GAP g1 (stretch): a two-link `calc`: choose the middle line, then one reason per link.
  calc (a + b) * (c + d)
      = a * (c + d) + b * (c + d) := by
        rw [Nat.add_mul]
    _ = a * c + a * d + (b * c + b * d) := by
        rw [Nat.mul_add, Nat.mul_add]
  -- <<< GAP g1

/-- `(n + 1) * (n + 2)`, multiplied out by `two_sums` in one link. -/
theorem consecutive_product (n : Nat) : (n + 1) * (n + 2) = n * n + 3 * n + 2 := by
  -- >>> GAP g2 (stretch): a two-link `calc`: one rewrite with `two_sums`, then a linear link.
  calc (n + 1) * (n + 2)
      = n * n + n * 2 + (1 * n + 1 * 2) := by
        rw [two_sums]
    _ = n * n + 3 * n + 2 := by
        omega
  -- <<< GAP g2

end TwoSums
