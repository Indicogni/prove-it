-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The assistant's definition, ∃ N before ∀ ε: only eventually constant sequences pass it, so
-- `holds_recip` is false for it, while `holds_const` and `kills_alt` hold.
∃ N, ∀ ε > 0, ∀ n ≥ N, abs (a n - L) < ε

theorem refute_holds_recip : ¬ SettleContract.Conv SettleContract.recip 0 := by
  unfold SettleContract.Conv
  rintro ⟨N, hN⟩
  have h := hN (1 / ((N : ℝ) + 1)) (by positivity) N (le_refl N)
  rw [SettleContract.recip, sub_zero, abs_of_pos (by positivity)] at h
  exact lt_irrefl _ h
