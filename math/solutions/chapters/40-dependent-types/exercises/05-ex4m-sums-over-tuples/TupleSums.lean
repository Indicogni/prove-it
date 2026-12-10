-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.BigOperators.Fin
/-!
# TupleSums
Stretch 40-05-ex4m (math lens). Mathlib's design for a tuple of `n` values: a function
`Fin n → ℕ`. You write the scaling of a tuple, then prove two facts about finite sums over
`Fin n`: scaling scales the sum, and one more coordinate at the end adds it to the sum. Nothing
here mentions a cast. Read `∑ i, a i` as "the sum of `a i` over every `i : Fin n`".
-/
namespace TupleSums

open Finset

/-- Multiply every coordinate of the tuple `a` by `c`. -/
-- >>> GAP s1 (stretch): one value for each index.
def scaleT (c : ℕ) {n : ℕ} (a : Fin n → ℕ) : Fin n → ℕ :=
  fun i => c * a i
-- <<< GAP s1

/-- The second coordinate of `(1, 2)`, scaled by 3, is 6. -/
theorem scaleT_at : scaleT 3 (fun i : Fin 2 => i.val + 1) 1 = 6 := by
  -- >>> GAP g1 (stretch): both sides are closed terms.
  rfl
  -- <<< GAP g1

/-- The first coordinate of `(1, 2, 3)`, scaled by 2, is 2. -/
theorem scaleT_at_zero : scaleT 2 (fun i : Fin 3 => i.val + 1) 0 = 2 := by
  -- >>> GAP g2 (stretch): both sides are closed terms.
  rfl
  -- <<< GAP g2

/-- Scaling every coordinate by `c` scales the sum by `c`. -/
theorem sum_scaleT (c : ℕ) {n : ℕ} (a : Fin n → ℕ) : ∑ i, scaleT c a i = c * ∑ i, a i := by
  -- >>> GAP g3 (stretch): the sum of the scaled tuple.
  simp only [scaleT]
  rw [Finset.mul_sum]
  -- <<< GAP g3

/-- One more coordinate `x` at the end, with `Fin.snoc`, adds `x` to the sum. The tuple has
`n + 1` coordinates, and no cast appears: why not? -/
theorem sum_snoc {n : ℕ} (a : Fin n → ℕ) (x : ℕ) :
    ∑ i, (Fin.snoc a x : Fin (n + 1) → ℕ) i = ∑ i, a i + x := by
  -- >>> GAP g4 (stretch): the sum over `n + 1` indices.
  rw [Fin.sum_univ_castSucc]
  simp only [Fin.snoc_castSucc, Fin.snoc_last]
  -- <<< GAP g4

end TupleSums
