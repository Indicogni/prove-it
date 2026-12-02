-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Frequently" instead of "eventually": past every input some value is close to L. The sawtooth
-- wave is 0 at every integer, so `kills_wave` fails at L = 0.
∀ ε > 0, ∀ M : ℝ, ∃ x ≥ M, abs (f x - L) ≤ ε

theorem refute_kills_wave : ¬ ∀ L : ℝ, ¬ OwnLimitAtInfinity.ConvergesAtTop OwnLimitAtInfinity.wave L := by
  intro h
  apply h 0
  unfold OwnLimitAtInfinity.ConvergesAtTop
  intro ε hε M
  refine ⟨((Int.ceil M : ℤ) : ℝ), Int.le_ceil M, ?_⟩
  rw [OwnLimitAtInfinity.wave, Int.fract_intCast, sub_self, abs_zero]
  exact le_of_lt hε
