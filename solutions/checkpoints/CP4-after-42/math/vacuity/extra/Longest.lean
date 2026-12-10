-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The longest shift instead of the shortest: `parity` repeats after 4 places too.
0 < p ∧ (∀ n, a (n + p) = a n) ∧ ∀ q, p < q → ∃ n, a (n + q) ≠ a n
theorem refute_period_parity : ¬ Period.IsPeriod Period.parity 2 :=
  fun h => by
    obtain ⟨n, hn⟩ := h.2.2 4 (by decide)
    exact hn (by simp only [Period.parity]; omega)
