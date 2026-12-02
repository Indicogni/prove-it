-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-ai1`): with `NoRollback` replaced by "s is the witness
-- state `onTwo`", the family `holds_family` is false at n = 0 (one version published, not two).

theorem refute_holds_family : ¬ ∀ n : Nat,
    ConfigReplica.NoRollback { published := n + 1, current := n + 1, history := [n + 1, n],
                               rolledBack := false } := by
  intro h
  have h0 := h 0
  unfold ConfigReplica.NoRollback ConfigReplica.onTwo at h0
  simp at h0
