-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The longest shift instead of the shortest: `light` comes back after 12 minutes too.
0 < c ∧ (∀ n, s (n + c) = s n) ∧ ∀ q, c < q → ∃ n, s (n + q) ≠ s n
theorem refute_cycle_light : ¬ Cycle.CycleOf Cycle.light 6 :=
  fun h => by
    obtain ⟨n, hn⟩ := h.2.2 12 (by decide)
    exact hn (by simp only [Cycle.light]; omega)
