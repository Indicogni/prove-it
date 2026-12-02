-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-review`): with `canInstall` replaced by `False`, no node
-- ever installs a promotion, so every reachable state has no primary and the witness
-- `primary_reachable` is false. This is the teammate's flaw in its purest form.

theorem refute_primary_reachable : ¬ Failover.Reachable Failover.onePrimary := by
  have h0 : ∀ t : Failover.Shard, Failover.Reachable t → t.primaries = 0 := by
    intro t h
    induction h with
    | start => rfl
    | step s u a hs ha ih =>
      cases ha with
      | promote hp => exact ih
      | install hi =>
        unfold Failover.canInstall at hi
        exact absurd hi id
      | demote hd => omega
      | lose hl => exact ih
  intro h
  have := h0 _ h
  exact absurd this (by decide)
