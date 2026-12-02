-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# MidFromTop
Lesson 23-04: a midpoint computed from the top, `hi - (hi - lo) / 2`. It subtracts half the gap
from `hi` instead of adding it to `lo`. Does it stay between `lo` and `hi` when `lo ≤ hi`? First
the pair near the top of the range that broke `(lo + hi) / 2`, then every pair.
-/
namespace MidFromTop

/-- A midpoint from the top: `hi` minus half the gap. -/
def midTop (lo hi : UInt64) : UInt64 := hi - (hi - lo) / 2

/-- info: 18446744073709551607 -/
#guard_msgs in
#eval midTop 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE

theorem midTop_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midTop lo hi ∧ midTop lo hi ≤ hi := by
  unfold midTop
  bv_decide

end MidFromTop
