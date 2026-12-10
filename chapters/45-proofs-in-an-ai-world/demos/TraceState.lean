-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TraceState
In a project with no anchors, how do you get the exact goal at a line to paste into a request?
`trace_state` prints the goal as a message when Lean builds the file. What does it print here?
-/
namespace TraceState

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/--
warning: declaration uses `sorry`
---
trace: xs : List Nat
h : xs ≠ []
⊢ best xs ∈ xs
-/
#guard_msgs in
theorem best_mem (xs : List Nat) (h : xs ≠ []) : best xs ∈ xs := by
  trace_state
  sorry

end TraceState
