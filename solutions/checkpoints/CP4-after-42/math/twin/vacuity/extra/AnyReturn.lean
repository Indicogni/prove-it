-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Any return time, not the shortest: 12 minutes then counts as a cycle of `light`.
0 < c ∧ ∀ n, s (n + c) = s n
theorem refute_not_cycle_light_twelve : ¬ ¬ Cycle.CycleOf Cycle.light 12 :=
  fun h => h ⟨by decide, fun n => by simp only [Cycle.light]; omega⟩
