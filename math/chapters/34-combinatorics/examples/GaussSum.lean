-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GaussSum
Chapter 08's `sumTo` claim, twice the sum `0 + 1 + … + n` is `n * (n + 1)`, stated again with
Mathlib's `∑` over `Finset.range (n + 1)` and proved by induction on `n`. The zero case is a
computation. In the step, the goal's sum runs one term further than the hypothesis `ih`: what has
to happen to the goal before `ih` can be used, and what is left to do after it?
-/
namespace GaussSum

/-- Twice the sum of the numbers `0` to `n` is `n * (n + 1)`. -/
theorem two_mul_sum_range (n : ℕ) : 2 * ∑ i ∈ Finset.range (n + 1), i = n * (n + 1) := by
  induction n with -- @at g1
  | zero => rfl -- @at g2
  | succ k ih =>
    rw [Finset.sum_range_succ] -- @at g3
    rw [mul_add] -- @at g4
    rw [ih] -- @at g5
    ring -- @at g6

end GaussSum
