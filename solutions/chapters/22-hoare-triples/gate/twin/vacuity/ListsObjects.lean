-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 22-gate-twin`): with `IsFirstMatch` replaced by "a is one
-- of the reference logs", the family `holds_family` is false at n = 0.

theorem refute_holds_family : ¬ ∀ n : Nat, FirstMatch.IsFirstMatch [n] n 0 := by
  intro h
  have h0 := h 0
  unfold FirstMatch.IsFirstMatch FirstMatch.requestLog FirstMatch.quietLog at h0
  simp at h0
