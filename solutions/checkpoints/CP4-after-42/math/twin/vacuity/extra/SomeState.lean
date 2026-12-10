-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Some state comes back": `light` is green at minutes 0 and 1.
0 < c ∧ (∃ n, s (n + c) = s n) ∧ ∀ q, 0 < q → q < c → ∃ n, s (n + q) ≠ s n
theorem refute_not_cycle_light_one : ¬ ¬ Cycle.CycleOf Cycle.light 1 :=
  fun h => h ⟨by decide, ⟨0, by decide⟩, fun q hq hq1 => absurd hq1 (by omega)⟩
