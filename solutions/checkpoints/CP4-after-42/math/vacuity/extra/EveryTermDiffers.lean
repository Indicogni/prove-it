-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A shorter shift must change every term: `late`'s shift by 1 keeps place 0.
0 < p ∧ (∀ n, a (n + p) = a n) ∧ ∀ q, 0 < q → q < p → ∀ n, a (n + q) ≠ a n
theorem refute_period_late : ¬ Period.IsPeriod Period.late 3 :=
  fun h => h.2.2 1 (by decide) (by decide) 0 (by decide)
