-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A strict inequality: `ramp` moves by exactly 3, so `steady_ramp` is false for it.
∀ n : ℕ, |a (n + 1) - a n| < K
theorem refute_steady_ramp : ¬ SteadySteps.Steady 3 SteadySteps.ramp := by
  intro h
  have h1 := h 0
  norm_num [SteadySteps.ramp] at h1
