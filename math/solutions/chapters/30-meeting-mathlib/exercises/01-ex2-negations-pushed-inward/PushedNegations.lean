-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PushedNegations
Core exercise for lesson 30-01: two statements about real numbers whose proofs move a negation
inward. The first says there is no smallest positive real number; the second says that a real
number at most every positive number is at most zero. The last theorem applies the second one to
0, to show that its hypothesis can hold.
-/
namespace PushedNegations

/-- No positive real number is at most every positive real number. -/
theorem no_smallest_positive : ¬ ∃ ε : ℝ, 0 < ε ∧ ∀ δ : ℝ, 0 < δ → ε ≤ δ := by
  -- >>> GAP g1 (core): push the negation inward, then give a smaller positive number for each ε.
  push Not
  intro ε hε
  use ε / 2
  exact ⟨half_pos hε, half_lt_self hε⟩
  -- <<< GAP g1

/-- A real number that is at most every positive real number is at most zero. -/
theorem nonpos_of_le_all_pos (x : ℝ) (h : ∀ ε : ℝ, 0 < ε → x ≤ ε) : x ≤ 0 := by
  -- >>> GAP g2 (core): argue by contradiction, push the negation in the new hypothesis, use `h`.
  by_contra hx
  push Not at hx
  exact not_lt.mpr (h (x / 2) (half_pos hx)) (half_lt_self hx)
  -- <<< GAP g2

/-- `nonpos_of_le_all_pos` applied at `x = 0`: zero is at most every positive number. -/
theorem nonpos_of_le_all_pos_witness : (0 : ℝ) ≤ 0 :=
  nonpos_of_le_all_pos 0 (fun _ hε => hε.le)

end PushedNegations
