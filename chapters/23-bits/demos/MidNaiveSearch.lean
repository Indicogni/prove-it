-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# MidNaiveSearch
Lesson 23-02, IN YOUR EDITOR: the midpoint claim at 64 bits, unfolded and handed to `bv_decide`.
Put the cursor at the end of the `bv_decide` line and read the Infoview: what pair does it
report, and is `lo ≤ hi` for that pair?
-/
namespace MidNaiveSearch

/-- The midpoint of `lo` and `hi`, as first written: add, then halve. -/
def midNaive (lo hi : UInt64) : UInt64 := (lo + hi) / 2

/--
error: The prover found a counterexample, consider the following assignment:
hi = 18446744073709551615
lo = 18446744073709551615
-/
#guard_msgs in
theorem midNaive_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midNaive lo hi ∧ midNaive lo hi ≤ hi := by
  unfold midNaive -- @at u1
  bv_decide -- @at b1

end MidNaiveSearch
