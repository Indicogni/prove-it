-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoSums
Stretch item for chapter 07 (lesson 07-05). First, a product of two sums multiplied out over
`Nat`; then that theorem used as the reason for one link of a second calculation, the product of
two consecutive numbers after `n`. The link terms are written for you, for now: the course does not
yet let you type `+` and `*` in your own lines. Nothing here is about `Int` or real numbers.
-/
namespace TwoSums

/-- Every term of the first sum times every term of the second. -/
theorem two_sums (a b c d : Nat) : (a + b) * (c + d) = a * c + a * d + (b * c + b * d) := by
  calc (a + b) * (c + d)
      = a * (c + d) + b * (c + d) := by
        -- >>> GAP g1 (stretch): spread the product over the first sum.
        rw [Nat.add_mul]
        -- <<< GAP g1
    _ = a * c + a * d + (b * c + b * d) := by
        -- >>> GAP g2 (stretch): spread each product over the second sum.
        rw [Nat.mul_add, Nat.mul_add]
        -- <<< GAP g2

/-- `(n + 1) * (n + 2)`, multiplied out by `two_sums` in one link. -/
theorem consecutive_product (n : Nat) : (n + 1) * (n + 2) = n * n + 3 * n + 2 := by
  calc (n + 1) * (n + 2)
      = n * n + n * 2 + (1 * n + 1 * 2) := by
        -- >>> GAP g3 (stretch): one rewrite with the theorem you proved above.
        rw [two_sums]
        -- <<< GAP g3
    _ = n * n + 3 * n + 2 := by
        -- >>> GAP g4 (stretch): this link is linear.
        omega
        -- <<< GAP g4

end TwoSums
