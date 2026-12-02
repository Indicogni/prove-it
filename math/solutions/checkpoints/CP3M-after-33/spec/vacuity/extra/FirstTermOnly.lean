-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Only the first term is tested: it is 0 for `cubic`, every number divides it, and 4 is larger
-- than 3, so `step_cubic` is false for it.
d ∣ a 0 ∧ ∀ e, e ∣ a 0 → e ≤ d
theorem refute_step_cubic : ¬ Steps.StepOf Steps.cubic 3 :=
  fun h => absurd (h.2 4 (by decide)) (by decide)
