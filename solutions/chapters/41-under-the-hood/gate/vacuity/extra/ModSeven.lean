-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard: the integers modulo 7 satisfy the three laws, `rel_ref`, `rel_family`,
-- `kill_sum`, `kill_trunc` and `add_respects`; `kill_family` is false for it at a = 6.
(x.1 + y.2) % 7 = (y.1 + x.2) % 7
theorem refute_kill_family : ¬ ∀ a : Nat, ¬ IntQuot.IntRel (a + 1, 0) (0, 0) := by
  intro h
  apply h 6
  unfold IntQuot.IntRel
  decide
