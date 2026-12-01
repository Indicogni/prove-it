-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoubledSchedule
Lesson 10-05, the doubled schedule. A retry schedule is a list of delays in milliseconds, and
its total wait is their sum. Doubling every delay should double the total. What does the
`simp only` line leave in the step, and which fact about numbers finishes it? The file models
the schedule as a list; it says nothing about clocks, timers or a running client.
-/
namespace DoubledSchedule

/-- The total wait of a retry schedule: the sum of its delays. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- The schedule with every delay doubled. -/
def doubleDelays : List Nat → List Nat
  | [] => []
  | d :: ds => 2 * d :: doubleDelays ds

/-- Doubling every delay doubles the total wait. -/
theorem totalWait_doubleDelays (ds : List Nat) :
    totalWait (doubleDelays ds) = 2 * totalWait ds := by
  induction ds with
  | nil => rfl -- @at d0
  | cons d ds ih =>
    simp only [doubleDelays, totalWait] -- @at d1
    omega -- @at d2

end DoubledSchedule
