-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BinomialSmall
The expansion of `(x + 1) ^ k` for the three exponents `k = 0, 1, 2`, with the coefficients read
off Pascal's triangle. `x` is any natural number, so `decide` has nothing to evaluate. How many
goals does `fin_cases hk` leave, and what stands in place of `k` in each? The file covers three
exponents only; the general expansion is Mathlib's `add_pow`.
-/
namespace BinomialSmall

/-- For `k` in `Finset.range 3`, `(x + 1) ^ k` is the sum of `k.choose i * x ^ i` for `i` from
`0` to `k`. -/
theorem binomial_small (x k : ℕ) (hk : k ∈ Finset.range 3) :
    (x + 1) ^ k = ∑ i ∈ Finset.range (k + 1), k.choose i * x ^ i := by
  fin_cases hk -- @at c1
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_self] -- @at c2
    ring -- @at c3
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_zero_right,
      Nat.choose_self]
    ring -- @at c5
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_zero_right,
      Nat.choose_one_right, Nat.choose_self]
    ring -- @at c7

end BinomialSmall
