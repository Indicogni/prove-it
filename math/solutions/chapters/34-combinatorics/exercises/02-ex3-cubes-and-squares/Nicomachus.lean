-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# Nicomachus
Stretch for lesson 34-02. Add the cubes `0 ^ 3 + 1 ^ 3 + … + n ^ 3` and compare with the square of
`0 + 1 + … + n`: for `n = 3`, `1 + 8 + 27 = 36` and `(1 + 2 + 3) ^ 2 = 36`. Is that true for every
`n`? The induction step needs a fact about the plain sum that the statement does not mention.
Natural numbers only.
-/
namespace Nicomachus

-- >>> GAP helpers (stretch): state and prove the fact about 0 + 1 + … + n that the step needs.
theorem two_mul_sum (n : ℕ) : 2 * (Finset.range (n + 1)).sum (fun i => i) = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    ring
-- <<< GAP helpers

/-- The sum of the cubes up to `n` is the square of the sum up to `n`. -/
theorem sum_cubes (n : ℕ) :
    ∑ i ∈ Finset.range (n + 1), i ^ 3 = (∑ i ∈ Finset.range (n + 1), i) ^ 2 := by
  -- >>> GAP g1 (stretch): induction on n, with your helper in the step.
  induction n with
  | zero => rfl
  | succ k ih =>
    have h := two_mul_sum k
    rw [Finset.sum_range_succ, ih, Finset.sum_range_succ (fun i => i) (k + 1)]
    nlinarith [h]
  -- <<< GAP g1

end Nicomachus
