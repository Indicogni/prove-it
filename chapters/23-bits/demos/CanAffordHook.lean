-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CanAffordHook
The chapter's hook. A payments service checks that a balance covers a price plus a fee, all in
the smallest currency unit, as unsigned 64-bit integers. The balance is 100. The price is the
largest 64-bit value, written in hexadecimal. What does the check return, and what is the price
plus the fee?
-/
namespace CanAffordHook

/-- The affordability check as shipped: the price plus the fee must not exceed the balance. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

/-- info: true -/
#guard_msgs in
#eval canAfford 100 0xFFFF_FFFF_FFFF_FFFF 2

/-- info: 1 -/
#guard_msgs in
#eval (0xFFFF_FFFF_FFFF_FFFF : UInt64) + 2

end CanAffordHook
