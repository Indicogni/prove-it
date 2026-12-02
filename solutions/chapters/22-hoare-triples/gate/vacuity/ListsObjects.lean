-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 22-gate`): with `IsMaxOf` replaced by "a is one of the
-- reference batches", the family `holds_family` is false at n = 0.

theorem refute_holds_family : ¬ ∀ n : Nat, Peak.IsMaxOf [n] n := by
  intro h
  have h0 := h 0
  unfold Peak.IsMaxOf Peak.batch Peak.twice at h0
  simp at h0
