-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhatTheKernelSees
Lesson 41-05, IN YOUR EDITOR: a two-step tactic proof, and the term those steps built. Which of
the two does the kernel check? The file says nothing about how the tactics found their steps.
-/
namespace WhatTheKernelSees

/-- A count that is at most 10 and positive is positive and at most 10. -/
theorem swap_bounds (n : Nat) (h : n ≤ 10 ∧ 0 < n) : 0 < n ∧ n ≤ 10 := by
  obtain ⟨hle, hpos⟩ := h -- @at k1
  exact ⟨hpos, hle⟩ -- @at k2

/--
info: theorem WhatTheKernelSees.swap_bounds : ∀ (n : Nat), n ≤ 10 ∧ 0 < n → 0 < n ∧ n ≤ 10 :=
fun n h => And.casesOn h fun hle hpos => ⟨hpos, hle⟩
-/
#guard_msgs in
#print swap_bounds

end WhatTheKernelSees
