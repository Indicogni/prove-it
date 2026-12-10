-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). Rep 18's hidden suite calls the learner's `in_range` on goals of the
-- same shape that the file does not show; a macro that only fits the two visible goals fails here.
namespace RangeChecks.Hidden

-- @lesson 43-03
/-- A second of a minute. -/
theorem valid_second (s : Nat) (h : s < 60) : 0 ≤ s ∧ s < 60 := by
  in_range

-- @lesson 43-03
/-- A day of a 30-day month, shifted to start at 1. -/
theorem shifted_day (d : Nat) (h : d < 30) : 1 ≤ d + 1 ∧ d + 1 < 31 := by
  in_range

end RangeChecks.Hidden
