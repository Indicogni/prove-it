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
# SumCastMismatch
Lesson 31-02 (misconception M53): a hypothesis about the cast of a sum, offered with `exact` as
a proof about the sum of two casts.
-/
namespace SumCastMismatch

theorem total_as_real (a b : ℕ) (h : ((a + b : ℕ) : ℝ) = 5) : (a : ℝ) + b = 5 := by
  exact h

end SumCastMismatch
