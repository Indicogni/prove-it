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
# LinearCombinationResidue
Lesson 31-05: `linear_combination` asked to prove `x = 3` from two equations, first with the
combination `h1 + h2` and then with `(h1 + h2) / 2`.
-/
namespace LinearCombinationResidue

theorem x_eq_three (x y : ℝ) (h1 : x + y = 5) (h2 : x - y = 1) : x = 3 := by
  linear_combination h1 + h2

theorem x_eq_three' (x y : ℝ) (h1 : x + y = 5) (h2 : x - y = 1) : x = 3 := by
  linear_combination (h1 + h2) / 2

end LinearCombinationResidue
