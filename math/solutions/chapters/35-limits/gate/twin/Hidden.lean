-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace OwnLimitAtInfinity.Hidden
open OwnLimitAtInfinity

/-- Witness: the hypotheses of the product law can hold. `product_law` applied to the decay
curve, which converges to 0, and the constant function 2. -/
-- @lesson 35-02
theorem product_law_witness : ConvergesAtTop (fun x => decay x * 2) (0 * 2) :=
  product_law holds_decay (holds_const 2)

/-- Witness: the hypothesis of `necessary` can hold. -/
-- @lesson 35-01
theorem necessary_witness : ∃ M, ∀ x ≥ M, |decay x - 0| < 1 :=
  necessary holds_decay

/-- 1 / x converges to 0 at infinity: a function the file does not name, reached through your
bridge and the library. -/
-- @lesson 35-04
theorem one_over_x : ConvergesAtTop (fun x => 1 / x) 0 := by
  rw [bridge]
  exact Filter.Tendsto.div_atTop tendsto_const_nhds Filter.tendsto_id

/-- The square function converges to no real number at infinity. -/
-- @lesson 35-03
theorem square_diverges (L : ℝ) : ¬ ConvergesAtTop (fun x => x * x) L := by
  rw [bridge]
  apply not_tendsto_nhds_of_tendsto_atTop
  exact Filter.Tendsto.atTop_mul_atTop₀ Filter.tendsto_id Filter.tendsto_id

/-- The square of the decay curve converges to 0, by your product law. -/
-- @lesson 35-02
theorem decay_squared : ConvergesAtTop (fun x => decay x * decay x) 0 := by
  have h := product_law holds_decay holds_decay
  rw [mul_zero] at h
  exact h

/-- 3 times the decay curve converges to 0, by your product law with a constant factor. -/
-- @lesson 35-02
theorem three_decay : ConvergesAtTop (fun x => 3 * decay x) 0 := by
  have h := product_law (holds_const 3) holds_decay
  rw [mul_zero] at h
  exact h

/-- A function converges to at most one limit at infinity: your bridge carries Mathlib's
uniqueness over. -/
-- @lesson 35-04
theorem limit_unique {f : ℝ → ℝ} {L M : ℝ} (hL : ConvergesAtTop f L)
    (hM : ConvergesAtTop f M) : L = M :=
  tendsto_nhds_unique ((bridge f L).mp hL) ((bridge f M).mp hM)

end OwnLimitAtInfinity.Hidden
