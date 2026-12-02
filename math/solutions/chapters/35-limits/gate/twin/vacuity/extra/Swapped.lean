-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The swapped definition, ∃ M before ∀ ε: only functions that are constant from some input on
-- pass it, so `holds_decay` is false for it.
∃ M : ℝ, ∀ ε > 0, ∀ x ≥ M, abs (f x - L) ≤ ε

theorem refute_holds_decay : ¬ OwnLimitAtInfinity.ConvergesAtTop OwnLimitAtInfinity.decay 0 := by
  unfold OwnLimitAtInfinity.ConvergesAtTop
  rintro ⟨M, hM⟩
  have hx : (0 : ℝ) ≤ max M 0 := le_max_right M 0
  have h := hM (1 / (2 * (max M 0 * max M 0 + 1))) (by positivity) (max M 0) (le_max_left M 0)
  rw [OwnLimitAtInfinity.decay, sub_zero, abs_of_pos (by positivity)] at h
  have hpos : (0 : ℝ) < max M 0 * max M 0 + 1 := by positivity
  rw [div_le_div_iff₀ hpos (by positivity)] at h
  linarith
