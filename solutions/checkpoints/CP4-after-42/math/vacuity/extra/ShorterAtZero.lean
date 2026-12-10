-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Shorter shifts compared at place 0 only: `late`'s shift by 1 agrees there.
0 < p ∧ (∀ n, a (n + p) = a n) ∧ ∀ q, 0 < q → q < p → a q ≠ a 0
theorem refute_period_late : ¬ Period.IsPeriod Period.late 3 :=
  fun h => h.2.2 1 (by decide) (by decide) (by decide)
