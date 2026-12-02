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
# CastTacticsAndTheContext
Lesson 31-02: four cast tactics on goals whose context already holds `h : lo ≤ hi`, with no
fact written in brackets. Which of them uses `h` on its own?
-/
namespace CastTacticsAndTheContext

theorem gap_push (lo hi : ℕ) (h : lo ≤ hi) : ((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo := by
  push_cast

theorem gap_zify (lo hi : ℕ) (h : lo ≤ hi) : hi - lo + lo = hi := by
  zify

theorem gap_norm (lo hi : ℕ) (h : lo ≤ hi) : ((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo := by
  norm_cast

theorem gap_exact (lo hi : ℕ) (h : lo ≤ hi) (h5 : hi - lo = 5) : (hi : ℤ) - lo = 5 := by
  exact_mod_cast h5

end CastTacticsAndTheContext
