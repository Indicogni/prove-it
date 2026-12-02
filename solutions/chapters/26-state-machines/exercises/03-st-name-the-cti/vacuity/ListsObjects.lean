-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-03-st`): with `PausedIdle` replaced by "r is the start
-- state `runnerStart`", the family `holds_active` is false at n = 0 (no token left, not one).

theorem refute_holds_active : ¬ ∀ n : Nat,
    NameTheCti.PausedIdle { mode := NameTheCti.Mode.active, tokens := 0, running := n } := by
  intro h
  have h0 := h 0
  unfold NameTheCti.PausedIdle NameTheCti.runnerStart at h0
  simp at h0
