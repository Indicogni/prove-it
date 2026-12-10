-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The step written without its absolute value: a step down of any size passes, and a step up is
-- bounded only on one side; `flip` steps down by 2 and up by 2, so that passes, but `nonneg_of_steady`
-- fails for the sequence that only goes down (bound -1).
∀ n : ℕ, a (n + 1) - a n ≤ K
theorem refute_nonneg_of_steady : ¬ (∀ (K : ℤ) (a : ℕ → ℤ), SteadySteps.Steady K a → 0 ≤ K) := by
  intro h
  have h1 := h (-1) (fun n => -(n : ℤ)) (by intro n; push_cast; ring_nf; norm_num)
  norm_num at h1
