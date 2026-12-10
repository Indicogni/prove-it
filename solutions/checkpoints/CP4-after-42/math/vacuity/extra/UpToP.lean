-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The bound `q ≤ p`: the shift by `p` itself must then change a term, which it never does.
0 < p ∧ (∀ n, a (n + p) = a n) ∧ ∀ q, 0 < q → q ≤ p → ∃ n, a (n + q) ≠ a n
theorem refute_period_parity : ¬ Period.IsPeriod Period.parity 2 :=
  fun h => by
    obtain ⟨n, hn⟩ := h.2.2 2 (by decide) (by decide)
    exact hn (by simp only [Period.parity]; omega)
