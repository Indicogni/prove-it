-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The distance of the inputs written without its absolute value: for x below y the right side is
-- negative, so `lip_abs` is false for it (at 0 and 1).
∀ x y : ℝ, |f x - f y| ≤ K * (x - y)
theorem refute_lip_abs : ¬ SlopeBound.Lip 1 (fun x => |x|) := by
  intro h
  have h1 := h 0 1
  norm_num at h1
