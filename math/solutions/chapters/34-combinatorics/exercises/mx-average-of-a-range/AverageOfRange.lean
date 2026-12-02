-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# AverageOfRange
Mixed item 34-mx. The numbers 0, 1, …, n − 1 have an average: their sum divided by how many there
are. Is it `(n − 1) / 2`, the midpoint of the first and the last? The statement computes in `ℚ`, so
that the division is exact, and asks for at least one number, `0 < n`. It says nothing about
averages of other lists of numbers.
-/
namespace AverageOfRange

/-- The average of 0, 1, …, n − 1 is `(n − 1) / 2`. -/
theorem average_range (n : ℕ) (hn : 0 < n) :
    (∑ i ∈ Finset.range n, (i : ℚ)) / n = (n - 1) / 2 := by
  -- >>> GAP g1 (mixed): prove it for every n with at least one number.
  have h := Finset.sum_range_id_mul_two n
  have hq := congrArg (fun x : ℕ => (x : ℚ)) h
  push_cast [Nat.cast_sub (by omega : 1 ≤ n)] at hq
  have hn' : (n : ℚ) ≠ 0 := by exact_mod_cast hn.ne'
  field_simp
  linarith
  -- <<< GAP g1

/-- `average_range` applied at `n = 4`: its hypothesis can hold. -/
theorem average_four :
    (∑ i ∈ Finset.range 4, ((i : ℕ) : ℚ)) / ((4 : ℕ) : ℚ) = (((4 : ℕ) : ℚ) - 1) / 2 :=
  average_range 4 (by norm_num)

end AverageOfRange
