-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# MeanLe
AI item 30-ai1. The statement an assistant was asked to prove: dividing the two-squares
inequality by a positive number `c` keeps it. Its one-line proof is in `output/Proof.lean.txt`.
Judge that proof first; then write a proof here that builds on this course's Mathlib.
-/
namespace MeanLe

/-- The two-squares inequality, divided by a positive number. -/
theorem mean_le (a b c : ℝ) (hc : 0 < c) : 2 * a * b / c ≤ (a ^ 2 + b ^ 2) / c := by
  -- >>> GAP g1 (ai): a proof that builds on this pin, with names you have checked.
  exact div_le_div_of_nonneg_right (two_mul_le_add_sq a b) hc.le
  -- <<< GAP g1

/-- Witness: `mean_le` at `a := 1`, `b := 2`, `c := 2`, where `0 < 2` holds, so its hypothesis can
hold. -/
theorem mean_le_witness : (2 * 1 * 2 : ℝ) / 2 ≤ ((1 : ℝ) ^ 2 + 2 ^ 2) / 2 :=
  mean_le 1 2 2 two_pos

end MeanLe
