-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HeartbeatBudget
Lesson 11-06: what a heartbeat timeout looks like. Heartbeats count the work Lean does on one
declaration; `maxHeartbeats` caps it. The first proof runs under a budget far below the default
and stops; the second, with a larger budget, finishes. What does the message tell you about why
the work was large?
-/
namespace HeartbeatBudget

/-- The numbers below `n`, largest first. -/
def countDown : Nat → List Nat
  | 0 => []
  | n + 1 => n :: countDown n

/-- The sum of a list of numbers. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/--
error: Tactic `simp` failed with a nested error:
(deterministic) timeout at `simp`, maximum number of heartbeats (200) has been reached

Note: Use `set_option maxHeartbeats <num>` to set the limit.

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
set_option maxHeartbeats 200 in
example : total (countDown 100) = 4950 := by
  simp only [countDown, total]

set_option maxHeartbeats 2000 in
/-- The same proof with ten times the budget. -/
theorem total_countDown_100 : total (countDown 100) = 4950 := by
  simp only [countDown, total]

end HeartbeatBudget
