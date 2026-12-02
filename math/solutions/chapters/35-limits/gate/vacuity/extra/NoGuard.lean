-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- No `ε > 0` guard: the sceptic may play ε = -1, and no distance is at most -1, so nothing
-- converges; `holds_three` is false for it.
∀ ε : ℝ, ∃ N : ℕ, ∀ n ≥ N, abs (a n - L) ≤ ε

theorem refute_holds_three : ¬ OwnLimit.ConvergesTo OwnLimit.threeOver 0 := by
  unfold OwnLimit.ConvergesTo
  intro h
  obtain ⟨N, hN⟩ := h (-1)
  have h₁ := hN N (le_refl N)
  have h₂ := abs_nonneg (OwnLimit.threeOver N - 0)
  linarith
