-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "No smaller number" for "no larger number": 1 divides every term and is smaller than 3, so
-- `step_cubic` is false for it.
(∀ n, d ∣ a n) ∧ ∀ e, (∀ n, e ∣ a n) → d ≤ e
theorem refute_step_cubic : ¬ Steps.StepOf Steps.cubic 3 :=
  fun h => absurd (h.2 1 (fun n => Nat.one_dvd _)) (by decide)
