-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# KernelDecide
Warm-up for lesson 23-05. The payments check as shipped approves an account with balance 0 for a
price of `2 ^ 63` plus a fee of `2 ^ 63`. Turn that approval into a theorem the kernel checks, with
one tactic. The statement is written with powers, as a bug report would write it.
-/
namespace KernelDecide

/-- The affordability check as shipped: it adds before it compares. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

/-- The shipped check approves an empty account for a price and a fee of `2 ^ 63` each. -/
theorem big_price_passes : canAfford 0 (2 ^ 63) (2 ^ 63) = true := by
  -- >>> GAP g1 (warm-up): one tactic that has the kernel evaluate the check.
  decide +kernel
  -- <<< GAP g1

end KernelDecide
