-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# AverageOfNothing
Lesson 31-04: the average of `count` measurements whose sum is `total`, as a rational number.
What is the average of no measurements?
-/
namespace AverageOfNothing

/-- The average of `count` measurements whose sum is `total`. -/
def average (total count : ℕ) : ℚ := (total : ℚ) / count

/-- info: 5 / 2 -/
#guard_msgs in
#eval average 10 4

/-- info: 0 -/
#guard_msgs in
#eval average 10 0

end AverageOfNothing
