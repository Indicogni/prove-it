-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text). CP3-M states task 1 (CURRICULUM §4.8 CP3-M: where a cast
  appeared and why `linarith` failed). The witness applies the locked theorem to a team that scored
  10 points in 4 games, so both hypotheses can hold at once. -/
namespace MeanFix.Hidden
open MeanFix

/-- Witness: 10 points in 4 games meets both hypotheses of `one_le_mean`. -/
-- @lesson 12-02
theorem one_le_mean_witness : 1 ≤ mean 10 4 :=
  one_le_mean 10 4 (by decide) (by decide)

end MeanFix.Hidden
