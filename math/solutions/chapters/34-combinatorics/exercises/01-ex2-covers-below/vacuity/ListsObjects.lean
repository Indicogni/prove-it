-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 34-01-ex2`): with `CoversBelow` replaced by "s is the
-- reference object `withFive`", the family `holds_family` is false at n = 0, where
-- `Finset.range 0` is empty and `withFive` is not.

theorem refute_holds_family : ¬ ∀ n : ℕ, BelowCover.CoversBelow (Finset.range n) n := by
  intro h
  have h0 := h 0
  unfold BelowCover.CoversBelow BelowCover.withFive at h0
  revert h0
  decide
