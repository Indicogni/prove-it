-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The divisibility read backwards, "every term divides d": the term 12 of `cubic` does not
-- divide 3, so `step_cubic` is false for it.
(∀ n, a n ∣ d) ∧ ∀ e, (∀ n, e ∣ a n) → e ≤ d
theorem refute_step_cubic : ¬ Steps.StepOf Steps.cubic 3 :=
  fun h => absurd (h.1 2) (by decide)
