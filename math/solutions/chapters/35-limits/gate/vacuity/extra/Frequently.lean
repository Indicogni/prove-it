-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Frequently" instead of "eventually": past every index some term is close to L. The
-- alternating sequence comes back to 1 at every even index, so `kills_alt` fails at L = 1.
∀ ε > 0, ∀ N : ℕ, ∃ n ≥ N, abs (a n - L) ≤ ε

theorem refute_kills_alt : ¬ ∀ L : ℝ, ¬ OwnLimit.ConvergesTo OwnLimit.alt L := by
  intro h
  apply h 1
  unfold OwnLimit.ConvergesTo
  intro ε hε N
  refine ⟨2 * N, by omega, ?_⟩
  have e : OwnLimit.alt (2 * N) = 1 := by
    unfold OwnLimit.alt
    simp
  rw [e, sub_self, abs_zero]
  exact le_of_lt hε
