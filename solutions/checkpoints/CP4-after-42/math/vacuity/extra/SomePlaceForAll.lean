-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- One place where every shorter shift fails, the quantifiers swapped: `pairs` has no such place.
0 < p ∧ (∀ n, a (n + p) = a n) ∧ ∃ n, ∀ q, 0 < q → q < p → a (n + q) ≠ a n
theorem refute_period_pairs : ¬ Period.IsPeriod Period.pairs 6 :=
  fun h => by
    obtain ⟨n, hn⟩ := h.2.2
    have h1 := hn 1 (by decide) (by decide)
    have h5 := hn 5 (by decide) (by decide)
    simp only [Period.pairs] at h1 h5
    omega
