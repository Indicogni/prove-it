-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Some term comes back": the shift by 1 of `late` agrees at place 0.
0 < p ∧ (∃ n, a (n + p) = a n) ∧ ∀ q, 0 < q → q < p → ∃ n, a (n + q) ≠ a n
theorem refute_not_period_late_one : ¬ ¬ Period.IsPeriod Period.late 1 :=
  fun h => h ⟨by decide, ⟨0, by decide⟩, fun q hq hq1 => absurd hq1 (by omega)⟩
