-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A strict inequality: at x = y both sides are 0, so no function meets it, and `lip_abs` is false
-- for it.
∀ x y : ℝ, |f x - f y| < K * |x - y|
theorem refute_lip_abs : ¬ SlopeBound.Lip 1 (fun x => |x|) := by
  intro h
  have h1 := h 0 0
  norm_num at h1
