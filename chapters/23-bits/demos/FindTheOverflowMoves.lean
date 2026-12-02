-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# FindTheOverflowMoves
Lesson 23-02: the midpoint claim at the real width, 64 bits, with the definition unfolded. Four
tactics could take the next step: `decide`, `omega`, `grind` and `bv_decide`. Before you run
them, predict what each one does here: prove the claim, say it is false, or stop.
-/
namespace FindTheOverflowMoves

/-- The midpoint of `lo` and `hi`, as first written: add, then halve. -/
def midNaive (lo hi : UInt64) : UInt64 := (lo + hi) / 2

theorem midNaive_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midNaive lo hi ∧ midNaive lo hi ≤ hi := by
  unfold midNaive
  sorry -- @at t1

end FindTheOverflowMoves
