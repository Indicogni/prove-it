-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# HalveFirst
Lesson 23-04: a midpoint that halves each end first, so that no sum can wrap. Is
`lo / 2 + hi / 2` between `lo` and `hi` for every pair with `lo ≤ hi`? Try one small pair by hand,
then read what `bv_decide` reports for 64-bit words.
-/
namespace HalveFirst

/-- A midpoint that halves first: neither half can be large enough to wrap. -/
def midHalves (lo hi : UInt64) : UInt64 := lo / 2 + hi / 2

/-- info: 0 -/
#guard_msgs in
#eval midHalves 1 1

/--
error: The prover found a counterexample, consider the following assignment:
hi = 18446744073709551615
lo = 18446744073709551615
-/
#guard_msgs in
theorem midHalves_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midHalves lo hi ∧ midHalves lo hi ≤ hi := by
  unfold midHalves
  bv_decide

end HalveFirst
