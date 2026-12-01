-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShippingSplit
Read-the-state item 09-01-st. A shop charges shipping below a total of `50` and gives a discount
from a total of `100`. `cost_extras_le` is proved, with an anchor on every step: read the
proof state at each anchor, answer the two questions in `ANSWERS.toml`, then prove
`free_shipping`.
-/
namespace ShippingSplit

/-- Shipping is free from a total of `50`, and `5` below it. -/
def shipping (total : Nat) : Nat := if 50 ≤ total then 0 else 5

/-- A discount of `10` from a total of `100`, and none below it. -/
def discount (total : Nat) : Nat := if 100 ≤ total then 10 else 0

/-- Shipping and discount together never exceed `10`. Two `if`s sit in one goal: which one does
the first `split` take apart? -/
theorem cost_extras_le (total : Nat) : shipping total + discount total ≤ 10 := by
  unfold shipping discount -- @at r1
  split -- @at r2
  · split -- @at r3
    · omega -- @at r4
    · omega -- @at r5
  · split -- @at r6
    · omega -- @at r7
    · omega -- @at r8

/-- A total that earns the discount also ships free. -/
-- >>> GAP g1 (read-state): split the `if` of `shipping`, and close each case.
theorem free_shipping (total : Nat) (h : 100 ≤ total) : shipping total = 0 := by
  unfold shipping
  split
  · rfl
  · omega
-- <<< GAP g1

/-- Witness: `free_shipping` at a total of `120`. -/
theorem free_shipping_witness : shipping 120 = 0 := free_shipping 120 (by decide)

end ShippingSplit
