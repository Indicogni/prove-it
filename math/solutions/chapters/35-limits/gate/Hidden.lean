-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace OwnLimit.Hidden
open OwnLimit

/-- Witness: the hypotheses of the sum law can hold. `sum_law` applied to 3 / (n + 1), which
converges to 0, and the constant sequence 1. -/
-- @lesson 35-02
theorem sum_law_witness : ConvergesTo (fun n => threeOver n + 1) (0 + 1) :=
  sum_law holds_three (holds_const 1)

/-- Witness: the hypothesis of `necessary` can hold. -/
-- @lesson 35-01
theorem necessary_witness : ∃ N, ∀ n ≥ N, |threeOver n - 0| < 1 :=
  necessary holds_three

/-- 5 / (n + 2) converges to 0: a sequence the file does not name, reached through your bridge
and the library. -/
-- @lesson 35-01
theorem five_over : ConvergesTo (fun n => 5 / ((n : ℝ) + 2)) 0 := by
  rw [bridge]
  exact Filter.Tendsto.div_atTop tendsto_const_nhds
    (Filter.Tendsto.atTop_add tendsto_natCast_atTop_atTop tendsto_const_nhds)

/-- The squares 0, 1, 4, 9, … converge to no real number. -/
-- @lesson 35-03
theorem squares_diverge (L : ℝ) : ¬ ConvergesTo (fun n => (n : ℝ) * (n : ℝ)) L := by
  rw [bridge]
  apply not_tendsto_nhds_of_tendsto_atTop
  exact Filter.Tendsto.atTop_mul_atTop₀ tendsto_natCast_atTop_atTop tendsto_natCast_atTop_atTop

/-- 2 + 3 / (n + 1) converges to 2, by your sum law. -/
-- @lesson 35-02
theorem two_plus_three_over : ConvergesTo (fun n => 2 + 3 / ((n : ℝ) + 1)) 2 := by
  have h := sum_law (holds_const 2) holds_three
  rw [add_zero] at h
  exact h

/-- A sequence converges to at most one limit: your bridge carries Mathlib's uniqueness over. -/
-- @lesson 35-04
theorem limit_unique {a : ℕ → ℝ} {L M : ℝ} (hL : ConvergesTo a L) (hM : ConvergesTo a M) :
    L = M :=
  tendsto_nhds_unique ((bridge a L).mp hL) ((bridge a M).mp hM)

/-- 3 / (n + 1) converges to 0 and to nothing else. -/
-- @lesson 35-03
theorem three_over_only_zero (L : ℝ) (h : ConvergesTo threeOver L) : L = 0 :=
  limit_unique h holds_three

end OwnLimit.Hidden
