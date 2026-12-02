-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-review`): with `Split.ofPercent p := default`, every
-- share gives the split with no canary, so `kills_quarter` is false.

theorem refute_kills_quarter :
    ¬ RolloutPercent.Split.ofPercent 25 = ⟨7500, 2500, rfl⟩ := by
  unfold RolloutPercent.Split.ofPercent
  intro h
  cases h
