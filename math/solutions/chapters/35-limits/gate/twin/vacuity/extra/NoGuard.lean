-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- No `ε > 0` guard: the sceptic may play ε = -1, and no distance is at most -1, so nothing
-- converges; `holds_decay` is false for it.
∀ ε : ℝ, ∃ M : ℝ, ∀ x ≥ M, abs (f x - L) ≤ ε

theorem refute_holds_decay : ¬ OwnLimitAtInfinity.ConvergesAtTop OwnLimitAtInfinity.decay 0 := by
  unfold OwnLimitAtInfinity.ConvergesAtTop
  intro h
  obtain ⟨M, hM⟩ := h (-1)
  have h₁ := hM M (le_refl M)
  have h₂ := abs_nonneg (OwnLimitAtInfinity.decay M - 0)
  linarith
