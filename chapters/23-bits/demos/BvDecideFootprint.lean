-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# BvDecideFootprint
Lessons 23-03 and 23-05: the safe midpoint, unfolded, proved by `bv_decide` for every pair of
64-bit numbers with `lo ≤ hi`. It builds. Which axioms does the proof depend on? Run
`./prove axioms` on this file, or put the cursor on the last line.
-/
namespace BvDecideFootprint

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

theorem midSafe_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe
  bv_decide

#print axioms midSafe_in_range

end BvDecideFootprint
