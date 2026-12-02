-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# IntervalCasesContrast
Lesson 34-05's `binomial_small`, with the bound written `k < 3` instead of `k ∈ Finset.range 3`, so
that `interval_cases` from lesson 33-04 does the split. Compare the goals after the split with the
ones `fin_cases` leaves in `examples/BinomialSmall.lean`: what is still in the context?
-/
namespace IntervalCasesContrast

/-- `(x + 1) ^ k` expanded for `k < 3`, split by `interval_cases`. -/
theorem binomial_small_lt (x k : ℕ) (hk : k < 3) :
    (x + 1) ^ k = ∑ i ∈ Finset.range (k + 1), k.choose i * x ^ i := by
  interval_cases k -- @at i1
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_self]
    ring
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_zero_right,
      Nat.choose_self]
    ring
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_zero_right,
      Nat.choose_one_right, Nat.choose_self]
    ring

end IntervalCasesContrast
