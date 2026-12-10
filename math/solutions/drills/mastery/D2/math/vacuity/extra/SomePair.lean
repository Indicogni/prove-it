-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "For some x and y" for "for all": x = y = 0 meets it for every function, so the square function
-- gets a bound and `not_lip_square` is false for it.
∃ x y : ℝ, |f x - f y| ≤ K * |x - y|
theorem refute_not_lip_square : ¬ ∀ K : ℝ, ¬ SlopeBound.Lip K SlopeBound.square := by
  intro h
  exact h 0 ⟨0, 0, by norm_num⟩
