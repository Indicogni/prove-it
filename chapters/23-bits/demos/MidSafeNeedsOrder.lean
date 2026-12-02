-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# MidSafeNeedsOrder
Lesson 23-04: the safe midpoint, with the hypothesis `lo ≤ hi` left out of the claim. Is
`lo + (hi - lo) / 2` between `lo` and `hi` for every pair? If `bv_decide` reports a pair, compare
`lo` with `hi`.
-/
namespace MidSafeNeedsOrder

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

/--
error: The prover found a counterexample, consider the following assignment:
lo = 18446744073709551613
hi = 9223372036854775802
-/
#guard_msgs in
theorem midSafe_in_range_any (lo hi : UInt64) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe
  bv_decide

end MidSafeNeedsOrder
