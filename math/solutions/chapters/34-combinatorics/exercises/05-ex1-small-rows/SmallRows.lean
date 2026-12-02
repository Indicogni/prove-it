-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SmallRows
Warm-up for lesson 34-05. Row 3 of Pascal's triangle reads the same from both ends: the entry in
place `k` equals the entry in place `3 - k`. `k` is a variable, so `decide` has nothing to evaluate
yet. Which tactic turns the one goal into closed goals, and how many does it leave? The theorem is
about row 3 only; symmetry for every row is `Nat.choose_symm`.
-/
namespace SmallRows

/-- Row 3 of Pascal's triangle is symmetric: `3.choose k = 3.choose (3 - k)` for `k` from 0 to 3. -/
theorem row_three_symm (k : ℕ) (hk : k ∈ Finset.range 4) :
    (3 : ℕ).choose k = (3 : ℕ).choose (3 - k) := by
  -- >>> GAP g1 (warm-up): row 3 reads the same from both ends.
  fin_cases hk
  all_goals decide
  -- <<< GAP g1

/-- `row_three_symm` at `k = 1`: its hypothesis can hold, and the conclusion compares the second
entry of row 3 with the third. -/
theorem row_three_symm_witness : (3 : ℕ).choose 1 = (3 : ℕ).choose (3 - 1) :=
  row_three_symm 1 (by decide)

end SmallRows
