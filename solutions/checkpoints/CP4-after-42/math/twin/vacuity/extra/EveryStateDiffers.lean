-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A shorter shift must change every state: `light`'s shift by 1 keeps minute 0.
0 < c ∧ (∀ n, s (n + c) = s n) ∧ ∀ q, 0 < q → q < c → ∀ n, s (n + q) ≠ s n
theorem refute_cycle_light : ¬ Cycle.CycleOf Cycle.light 6 :=
  fun h => h.2.2 1 (by decide) (by decide) 0 (by decide)
