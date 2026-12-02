-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideOnPow
Lesson 23-05: the chapter's opening example as a closed claim, price written `2 ^ 64 - 1`.
Nothing in it is unknown. `decide` evaluates the claim before the kernel checks it. Does it?
-/
namespace DecideOnPow

/-- The affordability check as shipped. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

theorem hook_passes : canAfford 100 (2 ^ 64 - 1) 2 = true := by
  decide

end DecideOnPow
