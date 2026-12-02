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
# RwEveryOccurrence
Lesson 31-05: `rw [h]` and `nth_rw 2 [h]` on the same goal, with `h : a = 2`.
-/
namespace RwEveryOccurrence

theorem rw_all (a : ℝ) (h : a = 2) : a + a = 2 * a := by
  rw [h]

theorem rw_second (a : ℝ) (h : a = 2) : a + a = 2 * a := by
  nth_rw 2 [h]

end RwEveryOccurrence
