-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
/-!
# SquareRows
Rep 13: manipulating `Finset.sum`. A square of tiles is laid one row at a time: the row with index
`i` adds `2 * i + 1` tiles round the corner of the square before it. Prove that the rows add up to
a square, then split a sum of two counts into two sums.
-/
namespace SquareRows

open Finset

/-- The rows with index 0 to `n - 1` hold `n ^ 2` tiles together. -/
theorem sum_odd_rows (n : ℕ) : ∑ i ∈ range n, (2 * i + 1) = n ^ 2 := by
  -- >>> GAP g1 (rep): induction on `n`; peel off the last row with `sum_range_succ`.
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, ih]
    ring
  -- <<< GAP g1

/-- Counting red tiles and twice the blue tiles row by row is the red total plus twice the blue
total. -/
theorem sum_two_counts (n : ℕ) (red blue : ℕ → ℕ) :
    ∑ i ∈ range n, (red i + 2 * blue i) = ∑ i ∈ range n, red i + 2 * ∑ i ∈ range n, blue i := by
  -- >>> GAP g2 (rep): split the sum of a sum, then move the constant factor out.
  rw [sum_add_distrib, mul_sum]
  -- <<< GAP g2

end SquareRows
