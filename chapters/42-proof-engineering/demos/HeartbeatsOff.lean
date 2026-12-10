-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HeartbeatsOff
Lesson 42-01: a correct proof with the heartbeat limit switched off around it. Lean accepts the
file. What does `./prove check` say about it?
-/
namespace HeartbeatsOff

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

set_option maxHeartbeats 0 in
/-- A small closed goal, checked with no heartbeat limit at all. -/
theorem tri_10 : tri 10 = 55 := by
  decide

end HeartbeatsOff
