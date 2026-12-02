-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-gate-twin`): a definition that returns its argument.
-- `complement p := p` keeps 30 at 30, so `kills_complement` is false.

theorem refute_kills_complement :
    ¬ Percent.Percent.complement ⟨30, by decide⟩ = ⟨70, by decide⟩ := by
  unfold Percent.Percent.complement
  simp
