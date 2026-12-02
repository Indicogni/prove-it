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
# RingTerritory
Lesson 31-03: `ring` on four equations: two polynomial identities, a natural-number subtraction
with the guard `b ≤ a` in the context, and an equation that needs a hypothesis.
-/
namespace RingTerritory

theorem square_of_sum (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  ring

theorem square_of_sum_nat (a b : ℕ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  ring

theorem sub_add_nat (a b : ℕ) (h : b ≤ a) : a - b + b = a := by
  ring -- @at r1

theorem ignores_h (a b : ℝ) (h : a = b) : a + 0 = b := by
  ring

end RingTerritory
