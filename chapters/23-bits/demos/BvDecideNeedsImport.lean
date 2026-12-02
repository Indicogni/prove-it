-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BvDecideNeedsImport
Lesson 23-02: the safe midpoint of a binary search over byte offsets, whose claim is true, given
to `bv_decide` after `unfold`. This file has no `import` line. What does `bv_decide` say?
-/
namespace BvDecideNeedsImport

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

/-- error: to use `bv_decide`, please include `import Std.Tactic.BVDecide` -/
#guard_msgs in
theorem midSafe_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe
  bv_decide

end BvDecideNeedsImport
