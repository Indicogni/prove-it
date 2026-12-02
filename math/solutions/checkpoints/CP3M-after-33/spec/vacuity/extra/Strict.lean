-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A strict bound: d itself divides every term, and d < d is false, so no step exists and
-- `step_cubic` is false for it.
(∀ n, d ∣ a n) ∧ ∀ e, (∀ n, e ∣ a n) → e < d
theorem refute_step_cubic : ¬ Steps.StepOf Steps.cubic 3 :=
  fun h => absurd (h.2 3 h.1) (by decide)
