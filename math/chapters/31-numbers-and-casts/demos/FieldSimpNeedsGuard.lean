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
# FieldSimpNeedsGuard
Lesson 31-04: `field_simp` on `x / x = 1`, without and with the hypothesis `x ≠ 0`.
-/
namespace FieldSimpNeedsGuard

theorem div_self_unguarded (x : ℝ) : x / x = 1 := by
  field_simp

theorem div_self_guarded (x : ℝ) (hx : x ≠ 0) : x / x = 1 := by
  field_simp

end FieldSimpNeedsGuard
