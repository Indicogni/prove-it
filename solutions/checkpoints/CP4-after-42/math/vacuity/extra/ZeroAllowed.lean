-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The shift by 0 allowed: every sequence repeats after 0 places, and no shorter shift exists.
(∀ n, a (n + p) = a n) ∧ ∀ q, 0 < q → q < p → ∃ n, a (n + q) ≠ a n
theorem refute_not_period_parity_zero : ¬ ¬ Period.IsPeriod Period.parity 0 :=
  fun h => h ⟨fun n => rfl, fun q hq hq0 => absurd hq0 (by omega)⟩
