-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Some step" for "every step": the squares take the step 1 from 0 to 1, so they get the bound 1
-- and `not_steady_squares` is false for it.
∃ n : ℕ, |a (n + 1) - a n| ≤ K
theorem refute_not_steady_squares : ¬ ∀ K : ℤ, ¬ SteadySteps.Steady K SteadySteps.squares := by
  intro h
  exact h 1 ⟨0, by norm_num [SteadySteps.squares]⟩
