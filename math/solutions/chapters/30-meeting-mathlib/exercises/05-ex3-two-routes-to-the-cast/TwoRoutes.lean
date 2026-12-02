-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# TwoRoutes
Stretch for lesson 30-05. One statement, the cast inequality with both sides cast from `ℕ` to
`ℝ`, proved twice. The first proof stays in the natural numbers and crosses to the reals once, at
the end. The second crosses first and does its work in the reals. Both use `two_mul_le_add_sq`;
which instances of the lemma does each route ask Lean to find?
-/
namespace TwoRoutes

/-- The two-squares inequality in `ℕ`, with both sides read as real numbers. Route one: a term
that proves the inequality in `ℕ` and then crosses to `ℝ`. -/
theorem cast_route (m n : ℕ) :
    ((2 * m * n : ℕ) : ℝ) ≤ ((m ^ 2 + n ^ 2 : ℕ) : ℝ) :=
  -- >>> GAP g1 (stretch): prove it in the natural numbers, then cross to the reals.
  Nat.cast_le.mpr (two_mul_le_add_sq m n)
  -- <<< GAP g1

/-- The same statement. Route two: move every cast inward first, then prove the inequality in
`ℝ`. -/
theorem cast_route_real (m n : ℕ) :
    ((2 * m * n : ℕ) : ℝ) ≤ ((m ^ 2 + n ^ 2 : ℕ) : ℝ) := by
  -- >>> GAP g2 (stretch): cross to the reals first, then prove it there.
  simp only [Nat.cast_mul, Nat.cast_ofNat, Nat.cast_add, Nat.cast_pow]
  exact two_mul_le_add_sq (m : ℝ) n
  -- <<< GAP g2

end TwoRoutes
