-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Some term" for "every term": 4 divides the first term of `cubic`, which is 0, and 4 is
-- larger than 3, so `step_cubic` is false for it.
(∃ n, d ∣ a n) ∧ ∀ e, (∃ n, e ∣ a n) → e ≤ d
theorem refute_step_cubic : ¬ Steps.StepOf Steps.cubic 3 :=
  fun h => absurd (h.2 4 ⟨0, by decide⟩) (by decide)
