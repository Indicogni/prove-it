-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Any period, not the shortest: 4 then counts as a period of `parity`.
0 < p ∧ ∀ n, a (n + p) = a n
theorem refute_not_period_parity_four : ¬ ¬ Period.IsPeriod Period.parity 4 :=
  fun h => h ⟨by decide, fun n => by simp only [Period.parity]; omega⟩
