-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# HalfAndGap
Warm-up for lesson 31-01. One worked proof is supplied: the half of 7 in ℕ. Four more closed
statements follow, about divisions, a remainder and a subtraction in ℕ and ℤ, with numbers the
lesson did not evaluate. Predict each right side before you read it, then prove each statement the
way the model does.
-/
namespace HalfAndGap

/-- A model to adapt: in ℕ, the half of 7 rounds down. -/
theorem half_nat : (7 / 2 : ℕ) = 3 := by
  decide

/-- In ℤ, -9 divided by 4. -/
theorem quot_neg : (-9 / 4 : ℤ) = -3 := by
  -- >>> GAP g1 (warm-up): prove it as the model does.
  sorry -- GAP
  -- <<< GAP g1

/-- In ℤ, the remainder of -9 on division by 4. -/
theorem rem_neg : (-9 % 4 : ℤ) = 3 := by
  -- >>> GAP g2 (warm-up): prove it as the model does.
  sorry -- GAP
  -- <<< GAP g2

/-- In ℤ, 9 divided by the negative number -4. -/
theorem quot_neg_divisor : (9 / -4 : ℤ) = -2 := by
  -- >>> GAP g3 (warm-up): prove it as the model does.
  sorry -- GAP
  -- <<< GAP g3

/-- In ℕ, 5 minus 12. -/
theorem gap_nat : (5 - 12 : ℕ) = 0 := by
  -- >>> GAP g4 (warm-up): prove it as the model does.
  sorry -- GAP
  -- <<< GAP g4

end HalfAndGap
