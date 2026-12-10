-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The inequality the wrong way round, "every step is at least K": `ramp` moves by exactly 3, so
-- `not_steady_ramp_two` is false for it (every step of `ramp` is at least 2).
∀ n : ℕ, K ≤ |a (n + 1) - a n|
theorem refute_not_steady_ramp_two : ¬ ¬ SteadySteps.Steady 2 SteadySteps.ramp := by
  intro h
  apply h
  intro n
  simp only [SteadySteps.ramp]
  push_cast
  ring_nf
  norm_num
