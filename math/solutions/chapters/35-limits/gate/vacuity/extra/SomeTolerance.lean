-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "There is a tolerance" instead of "for every tolerance": every bounded sequence passes with a
-- large enough ε. The alternating sequence stays within 1 of 0, so `kills_alt` fails at L = 0.
∃ ε > 0, ∃ N : ℕ, ∀ n ≥ N, abs (a n - L) ≤ ε

theorem refute_kills_alt : ¬ ∀ L : ℝ, ¬ OwnLimit.ConvergesTo OwnLimit.alt L := by
  intro h
  apply h 0
  unfold OwnLimit.ConvergesTo
  refine ⟨1, one_pos, 0, ?_⟩
  intro n _
  unfold OwnLimit.alt
  split <;> norm_num
