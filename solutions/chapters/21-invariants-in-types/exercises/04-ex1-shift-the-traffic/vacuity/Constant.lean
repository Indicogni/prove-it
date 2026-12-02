-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-04-ex1`): with `Split.shift s d := default`, every step
-- returns the split with all traffic on the stable version, so `shift_moves` is false: a step of
-- 100 from 9500 and 500 must leave 9400 on the stable version, not 10000.
theorem ShiftTraffic.refute_shift_moves :
    ¬ ShiftTraffic.Split.shift ⟨9500, 500, rfl⟩ 100 = ⟨9400, 600, rfl⟩ := by
  intro h
  have := congrArg ShiftTraffic.Split.stable h
  simp [ShiftTraffic.Split.shift, default] at this
