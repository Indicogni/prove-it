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
# RingDoesNotCancel
Lesson 31-04: `ring` on two laws of the average latency, the first true for every `count`, the
second only for a `count` that is not zero. Which one does `ring` prove, and what does it leave
of the other?
-/
namespace RingDoesNotCancel

/-- The average of `count` measurements whose sum is `total`. -/
def average (total count : ℕ) : ℚ := (total : ℚ) / count

theorem average_double (total count : ℕ) :
    average (2 * total) count = 2 * average total count := by
  unfold average
  push_cast
  ring

theorem average_const (count b : ℕ) (h : count ≠ 0) : average (count * b) count = b := by
  unfold average
  push_cast
  ring

end RingDoesNotCancel
