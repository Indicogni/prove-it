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
# PushCastDoesNotClose
Lesson 31-02: `push_cast` alone on the cast of a sum, on `x = x`, and followed by `rfl`.
-/
namespace PushCastDoesNotClose

theorem sum_cast (a b : ℕ) : ((a + b : ℕ) : ℝ) = (a : ℝ) + b := by
  push_cast

theorem self_eq (x : ℝ) : x = x := by
  push_cast

theorem sum_cast' (a b : ℕ) : ((a + b : ℕ) : ℝ) = (a : ℝ) + b := by
  push_cast
  rfl

end PushCastDoesNotClose
