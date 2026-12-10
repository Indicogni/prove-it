-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# KernelOwnBudget
Lesson 42-01, read only: `decide +kernel` skips the elaborator and asks the kernel to evaluate a
claim directly. The kernel is held to the same `maxHeartbeats` value, but it keeps a count of its
own. Under the cap of `DecideBudget.lean` (100), does the kernel finish the eighty-case claim that
`decide` could not? And does it finish one closed claim about a much larger number?
-/
namespace KernelOwnBudget

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

#guard_msgs in
set_option maxHeartbeats 100 in
example : ∀ n < 80, tri n ≤ n * n := by
  decide +kernel

/-- error: (kernel) deterministic timeout -/
#guard_msgs in
set_option maxHeartbeats 100 in
example : tri 20000 = 200010000 := by
  decide +kernel

end KernelOwnBudget
