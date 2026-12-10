-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard: "the same minutes modulo 60" (what the minute hand shows) relates no time and an
-- hour; `kill_mod` is false for it.
x.2 % 60 = y.2 % 60
theorem refute_kill_mod : ¬ ¬ Durations.DurRel (0, 0) (1, 0) := by
  intro h
  apply h
  unfold Durations.DurRel
  decide
