-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The swapped definition, ∃ N before ∀ ε (lesson 35-01, the hook's second line): only
-- eventually constant sequences pass it, so `holds_three` is false for it.
∃ N : ℕ, ∀ ε > 0, ∀ n ≥ N, abs (a n - L) ≤ ε

theorem refute_holds_three : ¬ OwnLimit.ConvergesTo OwnLimit.threeOver 0 := by
  unfold OwnLimit.ConvergesTo
  rintro ⟨N, hN⟩
  have h := hN (1 / ((N : ℝ) + 1)) (by positivity) N (le_refl N)
  rw [OwnLimit.threeOver, sub_zero, abs_of_pos (by positivity)] at h
  rw [div_le_div_iff_of_pos_right (by positivity)] at h
  linarith
