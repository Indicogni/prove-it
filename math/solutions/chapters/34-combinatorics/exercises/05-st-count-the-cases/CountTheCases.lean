-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CountTheCases
Read-the-state item 34-05-st. A teammate's draft (`demos/FourCasesDraft.lean`) splits
`hk : k ∈ Finset.range 4` with `fin_cases` and leaves one case as `sorry`. Read the goals the split
leaves, answer three questions in `ANSWERS.toml`, then write the whole proof here.
-/
namespace CountTheCases

/-- Choose `k` of 3 things, put the chosen ones in order and the others in order: for each `k`
from 0 to 3 this gives every ordering of all 3 things, `3!` of them. -/
theorem choose_mul_factorials_three (k : ℕ) (hk : k ∈ Finset.range 4) :
    (3 : ℕ).choose k * k.factorial * (3 - k).factorial = (3 : ℕ).factorial := by
  -- >>> GAP g1 (read-state): split hk as the draft does, then close every goal it leaves.
  fin_cases hk
  all_goals decide
  -- <<< GAP g1

/-- `choose_mul_factorials_three` at `k = 2`: its hypothesis can hold. -/
theorem choose_mul_factorials_three_witness :
    (3 : ℕ).choose 2 * (2 : ℕ).factorial * (3 - 2).factorial = (3 : ℕ).factorial :=
  choose_mul_factorials_three 2 (by decide)

end CountTheCases
