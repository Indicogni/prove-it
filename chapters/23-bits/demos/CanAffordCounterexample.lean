-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# CanAffordCounterexample
Lesson 23-02: the chapter's payments check, and the least you would expect of it: if it says yes, the price
alone fits in the balance. `bv_decide` searches all 64-bit balances, prices and fees. Which
triple does it report, and is it the chapter's opening example?
-/
namespace CanAffordCounterexample

/-- The affordability check as shipped: the price plus the fee must not exceed the balance. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

/--
error: The prover found a counterexample, consider the following assignment:
bal = 0
cost = 9223372036854775808
fee = 9223372036854775808
-/
#guard_msgs in
theorem canAfford_cost_le (bal cost fee : UInt64) (h : canAfford bal cost fee = true) :
    cost ≤ bal := by
  unfold canAfford at h
  bv_decide

end CanAffordCounterexample
