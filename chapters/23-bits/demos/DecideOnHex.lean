-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideOnHex
Lesson 23-05: the claim from `DecideOnPow`, with the price written as the hexadecimal literal
`0xFFFF_FFFF_FFFF_FFFF` instead of `2 ^ 64 - 1`. The value is the same. Does plain `decide` reach
it now?
-/
namespace DecideOnHex

/-- The affordability check as shipped. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

theorem hook_passes : canAfford 100 0xFFFF_FFFF_FFFF_FFFF 2 = true := by
  decide

/-- info: 'DecideOnHex.hook_passes' does not depend on any axioms -/
#guard_msgs in
#print axioms hook_passes

end DecideOnHex
