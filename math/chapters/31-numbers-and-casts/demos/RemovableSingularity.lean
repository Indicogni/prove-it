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
# RemovableSingularity
Lesson 31-04: the school simplification `(x ^ 2 - 1) / (x - 1) = x + 1`, stated for every real
`x`, and stated with the guard `x ≠ 1`.
-/
namespace RemovableSingularity

theorem unguarded_false : ¬ ∀ x : ℝ, (x ^ 2 - 1) / (x - 1) = x + 1 := by
  intro h
  have h1 := h 1
  norm_num at h1

theorem guarded (x : ℝ) (hx : x ≠ 1) : (x ^ 2 - 1) / (x - 1) = x + 1 := by
  have h : x - 1 ≠ 0 := sub_ne_zero.mpr hx
  field_simp
  ring

end RemovableSingularity
