-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# MidNaiveBvDecide
Lesson 23-02: the naive midpoint at the real width, 64 bits. There are far too many pairs to try
one by one. `bv_decide` turns the claim into a problem about bits and searches for a pair that
breaks it. Read its answer: what are `lo` and `hi`?
-/
namespace MidNaiveBvDecide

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
  unfold midNaive
  bv_decide

end MidNaiveBvDecide
