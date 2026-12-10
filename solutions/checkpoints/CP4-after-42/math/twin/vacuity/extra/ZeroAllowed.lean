-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- 0 minutes allowed: every schedule comes back after 0 minutes, and no shorter shift exists.
(∀ n, s (n + c) = s n) ∧ ∀ q, 0 < q → q < c → ∃ n, s (n + q) ≠ s n
theorem refute_not_cycle_beacon_zero : ¬ ¬ Cycle.CycleOf Cycle.beacon 0 :=
  fun h => h ⟨fun n => rfl, fun q hq hq0 => absurd hq0 (by omega)⟩
