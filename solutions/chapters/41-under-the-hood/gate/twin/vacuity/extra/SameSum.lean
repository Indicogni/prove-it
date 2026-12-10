-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard: "the parts add up to the same number" relates (1, 0) and (0, 1); `kill_sum` is
-- false for it.
x.1 + x.2 = y.1 + y.2
theorem refute_kill_sum : ¬ ¬ Durations.DurRel (1, 0) (0, 1) := by
  intro h
  apply h
  unfold Durations.DurRel
  decide
