-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CountGap.Hidden
open CountGap

/-- The statement the pull request describes: the margin is the real difference of the counts,
so the theorem must apply to it for every pair of counts, the smaller first or the larger. -/
-- @lesson 30-05
theorem margin_sq_le_states (m n : ℕ) : ((m : ℝ) - n) ^ 2 ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 :=
  margin_sq_le m n

end CountGap.Hidden
