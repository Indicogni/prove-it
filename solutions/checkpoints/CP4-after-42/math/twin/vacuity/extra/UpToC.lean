-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The bound `q ≤ c`: the shift by `c` itself must then change a state, which it never does.
0 < c ∧ (∀ n, s (n + c) = s n) ∧ ∀ q, 0 < q → q ≤ c → ∃ n, s (n + q) ≠ s n
theorem refute_cycle_beacon : ¬ Cycle.CycleOf Cycle.beacon 1 :=
  fun h => by
    obtain ⟨n, hn⟩ := h.2.2 1 (by decide) (by decide)
    exact hn rfl
