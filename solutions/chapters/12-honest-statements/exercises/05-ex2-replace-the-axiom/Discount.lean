-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Discount
Core exercise (code) for lesson 12-05. A shop takes 10 % off every price, rounding the discount
down. A teammate added a basic principle with `axiom` to finish a proof quickly. The principle is
true; is a proof that rests on it accepted? The file says nothing about prices that are not whole
numbers, or about rounding the way a till does.
-/
namespace Discount

/-- The price after 10 % off, rounded in the shop's favour: `price / 10` rounds the discount down. -/
def discount (price : Nat) : Nat := price - price / 10

/-- The teammate's basic principle: taking something away never makes a number bigger. It is true
on `Nat`, and Lean accepts it without a proof, because it is declared with `axiom`. -/
axiom sub_le_self' : ∀ a b : Nat, a - b ≤ a

-- >>> GAP g1 (core): the discounted price is never above the price; prove it without the axiom.
theorem discount_le (price : Nat) : discount price ≤ price := by
  unfold discount
  omega
-- <<< GAP g1

-- >>> GAP g2 (core): the discounted price plus the discount is the price.
theorem discount_add (price : Nat) : discount price + price / 10 = price := by
  unfold discount
  omega
-- <<< GAP g2

end Discount
