-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RunningTotal
A loop that adds `f 0`, `f 1`, … into an accumulator, written as a recursive function: after `n`
rounds the accumulator holds `total f n`. Is that the same number as Mathlib's
`∑ i ∈ Finset.range n, f i`, for every `f` and every `n`? Natural numbers only; nothing here is
about overflow or machine integers.
-/
namespace RunningTotal

/-- The accumulator of a loop over `0, 1, …, n - 1` that adds `f i` in round `i`. -/
def total (f : ℕ → ℕ) : ℕ → ℕ
  | 0 => 0
  | n + 1 => total f n + f n

/-- After `n` rounds, the loop's total is the sum of `f` over `Finset.range n`. -/
theorem total_eq_sum (f : ℕ → ℕ) (n : ℕ) : total f n = ∑ i ∈ Finset.range n, f i := by
  induction n with -- @at t1
  | zero => rfl -- @at t2
  | succ k ih =>
    rw [total] -- @at t3
    rw [ih] -- @at t4
    rw [Finset.sum_range_succ] -- @at t5

end RunningTotal
