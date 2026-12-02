-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-gate`): with `Inv s` replaced by `s = allCommitted`, the
-- start state is not in the list, so `inv_start` is false (at two replicas, for example).

theorem refute_inv_start : ¬ ∀ n : Nat, ConfigCommit.Inv (ConfigCommit.start n) := by
  intro h
  have h2 := h 2
  unfold ConfigCommit.Inv at h2
  cases h2
