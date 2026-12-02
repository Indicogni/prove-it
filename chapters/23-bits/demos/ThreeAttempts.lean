-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# ThreeAttempts
Lesson 23-02, read-the-state item `23-02-st`: a teammate tried `bv_decide` on two midpoint
helpers, three times. Read each message. Which counterexamples are inputs that really break the
claim, and which one breaks only `bv_decide`'s picture of the code?
-/
namespace ThreeAttempts

/-- The midpoint of `lo` and `hi`, as first written: add, then halve. -/
def midNaive (lo hi : UInt64) : UInt64 := (lo + hi) / 2

/-- A midpoint that does not add `lo` and `hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

/--
error: The prover found a counterexample, consider the following assignment:
hi = 18446744073709551615
lo = 18446744073709551615
-/
#guard_msgs in
theorem attempt_a (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midNaive lo hi ∧ midNaive lo hi ≤ hi := by
  unfold midNaive -- @at a1
  bv_decide -- @at a2

/--
error: The prover found a potentially spurious counterexample:
- It abstracted the following unsupported expressions as opaque variables:
  - midSafe lo hi
Consider the following assignment:
hi = 18446744073709551615
lo = 9223372036854775808
midSafe lo hi = 0
-/
#guard_msgs in
theorem attempt_b (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  bv_decide -- @at b1

theorem attempt_c (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe -- @at c1
  bv_decide -- @at c2

end ThreeAttempts
