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
# MidpointWrongTool
Lesson 31-03 (misconception M46, revisited): the two midpoint claims of `MidpointTwoTools.lean`
with the tools swapped.
-/
namespace MidpointWrongTool

theorem lo_le_mid_nat (lo hi : ℕ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  linarith

theorem lo_le_mid_real (lo hi : ℝ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  omega

end MidpointWrongTool
