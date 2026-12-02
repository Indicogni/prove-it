-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# TelescopePowers
A sum of differences of neighbouring powers of 2: `(2 - 1) + (4 - 2) + (8 - 4) + …`. Which terms
cancel, and what is left? The sum is taken in `ℤ`, the integers; would the same statement say the
same thing in `ℕ`?
-/
namespace TelescopePowers

/-- The differences `2 ^ (i + 1) - 2 ^ i` for `i` below `n` add up to `2 ^ n - 1`. -/
theorem telescope_pow (n : ℕ) :
    ∑ i ∈ Finset.range n, ((2 : ℤ) ^ (i + 1) - 2 ^ i) = 2 ^ n - 1 := by
  have h := Finset.sum_range_sub (fun i => (2 : ℤ) ^ i) n -- @at p1
  rw [h, pow_zero] -- @at p2

end TelescopePowers
