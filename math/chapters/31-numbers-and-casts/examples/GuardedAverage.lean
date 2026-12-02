-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite

/-!
# GuardedAverage
Lesson 31-04: two laws of the average latency. One is stated for every `count`, the other only
for a `count` that is not zero. Which one needs the guard, and at which step does the guard do
its work? Step through both proofs and watch the denominator.
-/
namespace GuardedAverage

/-- The average of `count` measurements whose sum is `total`. -/
def average (total count : ℕ) : ℚ := (total : ℚ) / count

/-- Doubling every measurement doubles the average. -/
theorem average_double (total count : ℕ) :
    average (2 * total) count = 2 * average total count := by
  unfold average -- @at s1
  push_cast -- @at s2
  ring -- @at s3

/-- When every request takes exactly `b` milliseconds, the average is `b`. -/
theorem average_const (count b : ℕ) (h : count ≠ 0) : average (count * b) count = b := by
  unfold average -- @at s4
  push_cast -- @at s5
  field_simp -- @at s6

/-- Witness: `average_const` applied where its guard holds, at `count := 4` and `b := 30`. -/
theorem average_const_witness : average (4 * 30) 4 = (30 : ℕ) :=
  average_const 4 30 (by decide)

end GuardedAverage
