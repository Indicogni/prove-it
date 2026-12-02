-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-mx`): with `LeaderNotFenced s` replaced by
-- `s = behind`, the family `holds_equal` is false at token 0.

theorem refute_holds_equal :
    ¬ ∀ k : Fin 256, WrappingTokens.LeaderNotFenced { issued := k, fence := k } := by
  intro h
  have h0 := h 0
  unfold WrappingTokens.LeaderNotFenced WrappingTokens.behind at h0
  cases h0
