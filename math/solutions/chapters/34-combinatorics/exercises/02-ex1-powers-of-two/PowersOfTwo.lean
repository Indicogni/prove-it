-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
/-!
# PowersOfTwo
Warm-up for lesson 34-02. Add the powers of 2 below `2 ^ n`, then add 1: `1 + 2 + 4 + … +
2 ^ (n - 1) + 1`. The claim is that the result is `2 ^ n`. Check it for small `n` in your head,
then prove it for every `n`. The statement is about natural numbers; it says nothing about bits
or overflow.
-/
namespace PowersOfTwo

/-- The powers `2 ^ 0` to `2 ^ (n - 1)`, plus one, make `2 ^ n`. -/
theorem sum_pow_two_add_one (n : ℕ) : ∑ i ∈ Finset.range n, 2 ^ i + 1 = 2 ^ n := by
  -- >>> GAP g1 (warm-up): the powers of 2 below `2 ^ n`, plus one, make `2 ^ n`, for every n.
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [Finset.sum_range_succ]
    omega
  -- <<< GAP g1

end PowersOfTwo
