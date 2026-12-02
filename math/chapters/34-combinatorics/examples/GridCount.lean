-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GridCount
Lesson 34-04's grid. Rows are indexed by `s`, columns by `t`, and the cell in row `i` and column
`j` holds a mark when `r i j` is true. Count the marks row by row, then column by column. Must
the two totals agree, whatever `r` is? The file says nothing about how many marks there are.
-/
namespace GridCount

/-- One mark is worth 1 and an empty cell 0. The total over rows equals the total over columns. -/
theorem rows_eq_columns (s t : Finset ℕ) (r : ℕ → ℕ → Prop) [DecidableRel r] :
    ∑ i ∈ s, ∑ j ∈ t, (if r i j then 1 else 0) =
      ∑ j ∈ t, ∑ i ∈ s, (if r i j then 1 else 0) := by
  rw [Finset.sum_comm] -- @at c1

end GridCount
