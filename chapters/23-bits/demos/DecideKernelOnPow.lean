-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideKernelOnPow
Lesson 23-05: the claim from `DecideOnPow`, checked with `decide +kernel`, which leaves the
evaluation to the kernel. Does it pass, and with which axioms?
-/
namespace DecideKernelOnPow

/-- The affordability check as shipped. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

theorem hook_passes : canAfford 100 (2 ^ 64 - 1) 2 = true := by
  decide +kernel

/-- info: 'DecideKernelOnPow.hook_passes' does not depend on any axioms -/
#guard_msgs in
#print axioms hook_passes

end DecideKernelOnPow
