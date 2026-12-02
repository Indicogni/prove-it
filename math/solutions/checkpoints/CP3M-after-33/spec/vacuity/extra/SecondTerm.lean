-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The step read as the second term (it is 3 for `cubic`, by coincidence): the second term of
-- `evens` is 10, not 2, so `step_evens` is false for it.
d = a 1
theorem refute_step_evens : ¬ Steps.StepOf Steps.evens 2 :=
  fun h => absurd (show 2 = Steps.evens 1 from h) (by decide)
