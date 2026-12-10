-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PriceTags
Rep 05: `rw` with `←` and `at`. A shop's equations between prices and stock, each used in the
direction the goal needs. `omega` and `simp` are switched off for this rep.
-/
namespace PriceTags

/-- Whatever holds of the tag `2 * price` (it fits the label, it is under the cap) holds of
`2 * (cost + margin)`, when the price is the cost plus margin. -/
theorem tag_from_cost (cost margin price : Nat) (fits : Nat → Prop) (hp : price = cost + margin)
    (ht : fits (2 * price)) : fits (2 * (cost + margin)) := by
  -- >>> GAP g1 (rep): rewrite `cost + margin` in the goal into `price`, right to left (`←`).
  rw [hp] at ht
  exact ht
  -- <<< GAP g1

/-- What is left on the shelf, once the stock is known to be 40. -/
theorem stock_left (stock sold left : Nat) (hl : left = stock - sold) (hs : stock = 40) :
    left = 40 - sold := by
  -- >>> GAP g2 (rep): rewrite the hypothesis `hl` with `hs`, then use it.
  rw [hs] at hl
  exact hl
  -- <<< GAP g2

/-- `tag_from_cost` applies to a cost of 8 and a margin of 2, with the cap 20. -/
theorem tag_from_cost_witness : 2 * (8 + 2) ≤ 20 := tag_from_cost 8 2 10 (· ≤ 20) rfl (by decide)

/-- `stock_left` applies to a stock of 40 with 15 sold. -/
theorem stock_left_witness : 25 = 40 - 15 := stock_left 40 15 25 rfl rfl

end PriceTags
