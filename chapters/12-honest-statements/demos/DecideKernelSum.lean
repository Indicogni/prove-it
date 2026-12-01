-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# DecideKernelSum
Read, do not write: `decide +kernel` is not part of the course yet. The same sum as in
`DecideRecursionLimit`, with the evaluation handed to the kernel instead of the elaborator.
Does it build, and what does the axiom list say?
-/
namespace DecideKernelSum

theorem big_sum : (List.range 1000).sum = 499500 := by
  decide +kernel

/-- info: 'DecideKernelSum.big_sum' does not depend on any axioms -/
#guard_msgs in
#print axioms big_sum

end DecideKernelSum
