-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Shorter shifts compared at minute 0 only: `light`'s shift by 1 agrees there.
0 < c ∧ (∀ n, s (n + c) = s n) ∧ ∀ q, 0 < q → q < c → s q ≠ s 0
theorem refute_cycle_light : ¬ Cycle.CycleOf Cycle.light 6 :=
  fun h => h.2.2 1 (by decide) (by decide) (by decide)
