-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Only the first half of the prose, "every term is a multiple of d": 1 divides every term of
-- every sequence, so the kill `not_step_cubic_one` is false for it.
∀ n, d ∣ a n
theorem refute_not_step_cubic_one : ¬ ¬ Steps.StepOf Steps.cubic 1 :=
  fun h => h (fun n => Nat.one_dvd _)
