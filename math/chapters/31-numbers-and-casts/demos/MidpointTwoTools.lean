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
# MidpointTwoTools
Lesson 31-03: "the midpoint is at least the lower end", stated over `ℕ` and over `ℝ`, each
closed by its own tool.
-/
namespace MidpointTwoTools

theorem lo_le_mid_nat (lo hi : ℕ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  omega

theorem lo_le_mid_real (lo hi : ℝ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  linarith

end MidpointTwoTools
