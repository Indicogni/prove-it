-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard: "same sum" (mutant M2) relates (2, 0) and (0, 2); `kill_sum` is false for it.
x.1 + x.2 = y.1 + y.2
theorem refute_kill_sum : ¬ ¬ IntQuot.IntRel (2, 0) (0, 2) := by
  intro h
  apply h
  unfold IntQuot.IntRel
  decide
