-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The inequality the wrong way round, "at least K times the distance": the absolute value fails it
-- at 1 and -1, so `lip_abs` is false for it.
∀ x y : ℝ, K * |x - y| ≤ |f x - f y|
theorem refute_lip_abs : ¬ SlopeBound.Lip 1 (fun x => |x|) := by
  intro h
  have h1 := h 1 (-1)
  norm_num at h1
