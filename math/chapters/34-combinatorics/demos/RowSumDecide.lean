-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RowSumDecide
Two rows of Pascal's triangle, each added up and compared with a power of 2, all by `decide`.
Each statement is closed and true. Which of them does `decide` finish, and what stops it on the
others? The file says nothing about any row it does not name.
-/
namespace RowSumDecide

/-- Row 30, added up by evaluation. -/
theorem row_thirty : ∑ k ∈ Finset.range 31, (30 : ℕ).choose k = 2 ^ 30 := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : ∑ k ∈ Finset.range 65, (64 : ℕ).choose k = 2 ^ 64 := by
  decide

end RowSumDecide
