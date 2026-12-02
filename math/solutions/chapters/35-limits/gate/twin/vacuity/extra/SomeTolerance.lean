-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "There is a tolerance" instead of "for every tolerance": every bounded function passes with a
-- large enough ε. The sawtooth wave stays within 1 of 0, so `kills_wave` fails at L = 0.
∃ ε > 0, ∃ M : ℝ, ∀ x ≥ M, abs (f x - L) ≤ ε

theorem refute_kills_wave : ¬ ∀ L : ℝ, ¬ OwnLimitAtInfinity.ConvergesAtTop OwnLimitAtInfinity.wave L := by
  intro h
  apply h 0
  unfold OwnLimitAtInfinity.ConvergesAtTop
  refine ⟨1, one_pos, 0, ?_⟩
  intro x _
  rw [OwnLimitAtInfinity.wave, sub_zero, abs_of_nonneg (Int.fract_nonneg x)]
  exact le_of_lt (Int.fract_lt_one x)
