-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-review`): with `canInstall` replaced by `True`, a node
-- installs with no promotion on the wire, so a run reaches two primaries and
-- `at_most_one_primary` is false.

theorem refute_at_most_one_primary :
    ¬ ∀ t : Failover.Shard, Failover.Reachable t → t.primaries ≤ 1 := by
  intro h
  have h2 := h { controller := 1, inFlight := 0, primaries := 2 }
    (Failover.Reachable.step _ _ Failover.Act.install
      (Failover.Reachable.step _ _ Failover.Act.install Failover.Reachable.start
        (Failover.Step.install _ (by unfold Failover.canInstall; trivial)))
      (Failover.Step.install _ (by unfold Failover.canInstall; trivial)))
  exact absurd h2 (by decide)
