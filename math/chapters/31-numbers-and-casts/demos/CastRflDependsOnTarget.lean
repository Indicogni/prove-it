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
# CastRflDependsOnTarget
Lesson 31-02, for a `:::deeper` fold: the cast of a sum against the sum of the casts, asked of
`rfl` three times, into `ℤ`, `ℚ` and `ℝ`, and then of the lemma `Nat.cast_add`. First, the cast into
`ℤ` against `Int.ofNat`. After the first,
`exact h` with a hypothesis about the cast of a sum and a goal about the sum of the casts, into `ℤ`.
-/
namespace CastRflDependsOnTarget

theorem cast_is_ofNat (n : ℕ) : ((n : ℕ) : ℤ) = Int.ofNat n := by
  rfl

theorem cast_add_int (a b : ℕ) : ((a + b : ℕ) : ℤ) = (a : ℤ) + b := by
  rfl

theorem exact_into_int (a b : ℕ) (h : ((a + b : ℕ) : ℤ) = 5) : (a : ℤ) + b = 5 := by
  exact h

theorem cast_add_rat (a b : ℕ) : ((a + b : ℕ) : ℚ) = (a : ℚ) + b := by
  rfl

theorem cast_add_real (a b : ℕ) : ((a + b : ℕ) : ℝ) = (a : ℝ) + b := by
  rfl

theorem cast_add_real' (a b : ℕ) : ((a + b : ℕ) : ℝ) = (a : ℝ) + b :=
  Nat.cast_add a b

end CastRflDependsOnTarget
