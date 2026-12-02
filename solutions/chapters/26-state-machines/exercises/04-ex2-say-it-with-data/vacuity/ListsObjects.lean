-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-04-ex2`): with `NoStale` replaced by "s is the witness
-- state `afterTwo`", the family `holds_in_order` is false at n = 0 (one lease issued, not two).

theorem refute_holds_in_order : ¬ ∀ n : Nat,
    NoStale.NoStale { issued := n + 1, sent := [n + 1, n], fence := n + 1, accepted := [n + 1, n],
                      stale := false } := by
  intro h
  have h0 := h 0
  unfold NoStale.NoStale NoStale.afterTwo at h0
  simp at h0
