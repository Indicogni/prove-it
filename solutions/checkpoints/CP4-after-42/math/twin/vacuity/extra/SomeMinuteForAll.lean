-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- One minute where every shorter shift fails, the quantifiers swapped: `light` has no such minute.
0 < c ∧ (∀ n, s (n + c) = s n) ∧ ∃ n, ∀ q, 0 < q → q < c → s (n + q) ≠ s n
theorem refute_cycle_light : ¬ Cycle.CycleOf Cycle.light 6 :=
  fun h => by
    obtain ⟨n, hn⟩ := h.2.2
    have h1 := hn 1 (by decide) (by decide)
    have h5 := hn 5 (by decide) (by decide)
    simp only [Cycle.light] at h1 h5
    omega
