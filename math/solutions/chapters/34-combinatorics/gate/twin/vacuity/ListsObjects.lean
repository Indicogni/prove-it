-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 34-gate-twin`): with `SharesRemainder s n` replaced by "s is
-- one of the reference objects `threeNumbers`, `withZero`", the family `holds_family` is false at
-- s = {0, 1} and n = 1, which is neither object.

theorem refute_holds_family : ¬ ∀ (s : Finset ℕ) (n : ℕ), 0 < n → n < s.card →
    CountingGateTwin.SharesRemainder s n := by
  intro h
  have h0 := h {0, 1} 1 (by decide) (by decide)
  unfold CountingGateTwin.SharesRemainder CountingGateTwin.threeNumbers CountingGateTwin.withZero at h0
  revert h0
  decide
