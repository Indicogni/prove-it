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
# TripleAcrossTypes
Lesson 31-02's math example. A Pythagorean triple of natural numbers, `a ^ 2 + b ^ 2 = c ^ 2`,
carried into the real numbers. The fact is about `ℕ` and the goal about `ℝ`: what has to happen
to the casts before one can prove the other?
-/
namespace TripleAcrossTypes

/-- A Pythagorean triple of natural numbers is still one after the cast into `ℝ`. -/
theorem pythag_real (a b c : ℕ) (h : a ^ 2 + b ^ 2 = c ^ 2) :
    (a : ℝ) ^ 2 + (b : ℝ) ^ 2 = (c : ℝ) ^ 2 := by
  exact_mod_cast h -- @at p1

/-- The triple 3, 4, 5, as real numbers. -/
theorem three_four_five_real : ((3 : ℕ) : ℝ) ^ 2 + ((4 : ℕ) : ℝ) ^ 2 = ((5 : ℕ) : ℝ) ^ 2 :=
  pythag_real 3 4 5 (by decide)

end TripleAcrossTypes
