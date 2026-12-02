-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-04-ex1`): with `Split.shift s d := s`, no step moves any
-- traffic, so `shift_moves` is false: a step of 100 from 9500 must leave 9400, not 9500.
theorem ShiftTraffic.refute_shift_moves :
    ¬ ShiftTraffic.Split.shift ⟨9500, 500, rfl⟩ 100 = ⟨9400, 600, rfl⟩ := by
  intro h
  have := congrArg ShiftTraffic.Split.stable h
  simp [ShiftTraffic.Split.shift] at this
