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
# QifyNeedsTheFacts
Lesson 31-04: `qify` on the midpoint of a binary search, first with no facts and then told
`lo ≤ hi` and `2 ∣ hi - lo`. What does it do with the subtraction and the division each time?
Last, `qify [h]` alone on the cast of the range length into `ℚ`.
-/
namespace QifyNeedsTheFacts

/-- The midpoint a binary search probes: `lo` plus half the gap. -/
def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2

theorem mid_eq_mean_untold (lo hi : ℕ) (hle : lo ≤ hi) (h : 2 ∣ hi - lo) :
    (mid lo hi : ℚ) = (lo + hi) / 2 := by
  unfold mid
  qify

theorem mid_eq_mean_told (lo hi : ℕ) (hle : lo ≤ hi) (h : 2 ∣ hi - lo) :
    (mid lo hi : ℚ) = (lo + hi) / 2 := by
  unfold mid
  qify [hle, h]
  ring

theorem gap_cast_of_le (lo hi : ℕ) (h : lo ≤ hi) : ((hi - lo : ℕ) : ℚ) = (hi : ℚ) - lo := by
  qify [h]

end QifyNeedsTheFacts
