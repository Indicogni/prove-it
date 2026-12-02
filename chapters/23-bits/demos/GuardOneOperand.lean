-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GuardOneOperand
Lesson 23-04: an affordability check that guards the price before it adds the fee. A balance of
100, a price of 1 and the largest fee. Does the guard stop the sum from wrapping?
-/
namespace GuardOneOperand

/-- The price is checked first, then the sum. -/
def guardCost (bal cost fee : UInt64) : Bool := cost ≤ bal && cost + fee ≤ bal

/-- info: 0 -/
#guard_msgs in
#eval (1 : UInt64) + 0xFFFF_FFFF_FFFF_FFFF

/-- info: true -/
#guard_msgs in
#eval guardCost 100 1 0xFFFF_FFFF_FFFF_FFFF

/-- Both checks pass, and the price plus the fee, as natural numbers, is more than the balance. -/
theorem guardCost_admits :
    guardCost 100 1 0xFFFF_FFFF_FFFF_FFFF = true ∧
      (100 : UInt64).toNat < (1 : UInt64).toNat + (0xFFFF_FFFF_FFFF_FFFF : UInt64).toNat := by
  decide

end GuardOneOperand
