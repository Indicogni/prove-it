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
# RangeLength
Core for lesson 31-02. A binary search keeps two indices `lo ≤ hi` of type `ℕ`; the range length
is `hi - lo`. Measured in real numbers, the range length plus `lo` gives back `hi`, but only when
`lo ≤ hi`. Prove that, show that the fact cannot be dropped, and bound the average of the two
indices by `hi`. The proofs are blank.
-/
namespace RangeLength

-- >>> GAP helpers (core): lemmas of your own about natural numbers, if you want them.
/-- The range length plus `lo` is `hi`, among natural numbers, when `lo ≤ hi`. -/
theorem gap_add_nat (lo hi : ℕ) (h : lo ≤ hi) : hi - lo + lo = hi := by
  omega

/-- The rounded-down average of `lo` and `hi` is at most `hi`, among natural numbers. -/
theorem mid_le_hi_nat (lo hi : ℕ) (h : lo ≤ hi) : (lo + hi) / 2 ≤ hi := by
  omega
-- <<< GAP helpers

/-- The range length, cast into `ℝ`, plus `lo` is `hi`, when `lo ≤ hi`. -/
theorem range_len_real (lo hi : ℕ) (h : lo ≤ hi) : ((hi - lo : ℕ) : ℝ) + lo = hi := by
  -- >>> GAP g1 (core): the subtraction happens in `ℕ`, the equation in `ℝ`.
  exact_mod_cast gap_add_nat lo hi h
  -- <<< GAP g1

/-- Without `lo ≤ hi` the same equation is false for some indices. -/
theorem range_len_needs_le : ¬ ∀ lo hi : ℕ, ((hi - lo : ℕ) : ℝ) + lo = hi := by
  -- >>> GAP g2 (core): pick indices with `lo > hi` and bring the claim back to `ℕ`.
  intro h
  have h1 := h 8 3
  have h2 : (3 - 8 : ℕ) + 8 = 3 := by exact_mod_cast h1
  omega
  -- <<< GAP g2

/-- The average of the two indices, rounded down in `ℕ` and cast into `ℝ`, is at most `hi`. -/
theorem mid_le_hi_real (lo hi : ℕ) (h : lo ≤ hi) : ((lo + hi) / 2 : ℕ) ≤ (hi : ℝ) := by
  -- >>> GAP g3 (core): the division happens in `ℕ`, the comparison in `ℝ`.
  exact_mod_cast mid_le_hi_nat lo hi h
  -- <<< GAP g3

/-- `range_len_real` applied to the range from 3 to 8. -/
theorem range_len_real_witness : ((8 - 3 : ℕ) : ℝ) + ((3 : ℕ) : ℝ) = ((8 : ℕ) : ℝ) :=
  range_len_real 3 8 (by decide)

/-- `mid_le_hi_real` applied to the range from 2 to 8. -/
theorem mid_le_hi_real_witness : (((2 + 8) / 2 : ℕ) : ℝ) ≤ ((8 : ℕ) : ℝ) :=
  mid_le_hi_real 2 8 (by decide)

end RangeLength
