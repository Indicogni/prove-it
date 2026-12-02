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
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Nat.Cast.Field
import Mathlib.Algebra.Order.Field.Basic

/-!
# MidpointExact
Lesson 31-04: the midpoint a binary search probes, carried into `ℚ` and out of `ℤ`. When is the
natural-number midpoint exactly the mean of `lo` and `hi`? And when indices arrive as integers,
how do you hand them to a function that takes natural numbers?
-/
namespace MidpointExact

/-- The midpoint a binary search probes: `lo` plus half the gap. -/
def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2

/-- When the gap is even, the midpoint is exactly the mean of `lo` and `hi`. -/
theorem mid_eq_mean (lo hi : ℕ) (hle : lo ≤ hi) (h : 2 ∣ hi - lo) :
    (mid lo hi : ℚ) = (lo + hi) / 2 := by
  unfold mid -- @at q1
  qify [hle, h] -- @at q2
  ring -- @at q3

/-- Integer indices that are not negative have a natural-number midpoint. -/
theorem mid_of_int (lo hi : ℤ) (hlo : 0 ≤ lo) (h : lo ≤ hi) :
    ∃ m : ℕ, (m : ℤ) = lo + (hi - lo) / 2 := by
  lift lo to ℕ using hlo -- @at l1
  lift hi to ℕ using (by omega) -- @at l2
  refine ⟨mid lo hi, ?_⟩ -- @at l3
  unfold mid -- @at l4
  omega -- @at l5

/-- Witness: `mid_eq_mean` where both guards hold, at `lo := 2` and `hi := 8`. -/
theorem mid_eq_mean_witness : (mid 2 8 : ℚ) = ((2 : ℕ) + (8 : ℕ)) / 2 :=
  mid_eq_mean 2 8 (by decide) (by decide)

/-- Witness: `mid_of_int` where both guards hold, at `lo := 2` and `hi := 8`. -/
theorem mid_of_int_witness : ∃ m : ℕ, (m : ℤ) = 2 + (8 - 2) / 2 :=
  mid_of_int 2 8 (by decide) (by decide)

end MidpointExact
