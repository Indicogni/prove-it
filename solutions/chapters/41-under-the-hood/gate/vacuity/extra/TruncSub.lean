-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard: truncated subtraction (mutant M1) relates (0, 1) and (0, 2), since both
-- differences are 0 in `Nat`; `kill_trunc` is false for it.
x.1 - x.2 = y.1 - y.2
theorem refute_kill_trunc : ¬ ¬ IntQuot.IntRel (0, 1) (0, 2) := by
  intro h
  apply h
  unfold IntQuot.IntRel
  decide
