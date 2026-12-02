-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubtractUnguarded
Lesson 23-04: an affordability check that never adds. It compares the fee with what is left of
the balance after the price. A balance of 100 and a price of 200: what is `bal - cost` as a
`UInt64`, and does the check say yes?
-/
namespace SubtractUnguarded

/-- The fee against what is left, with no guard on the price. -/
def restCovers (bal cost fee : UInt64) : Bool := fee ≤ bal - cost

/-- info: 18446744073709551516 -/
#guard_msgs in
#eval (100 : UInt64) - 200

/-- info: true -/
#guard_msgs in
#eval restCovers 100 200 5

/-- The check says yes, and the price plus the fee, as natural numbers, is more than the
balance. -/
theorem restCovers_admits :
    restCovers 100 200 5 = true ∧
      (100 : UInt64).toNat < (200 : UInt64).toNat + (5 : UInt64).toNat := by
  decide

end SubtractUnguarded
