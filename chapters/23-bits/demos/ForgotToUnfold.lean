-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# ForgotToUnfold
Lesson 23-02: the safe midpoint, whose claim is true, given to `bv_decide` without unfolding the
definition first. `bv_decide` still reports a counterexample. Is it a real one? Read the first
lines of the message.
-/
namespace ForgotToUnfold

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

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
theorem midSafe_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  bv_decide

end ForgotToUnfold
