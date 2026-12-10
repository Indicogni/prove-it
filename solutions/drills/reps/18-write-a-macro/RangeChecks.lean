-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RangeChecks
Rep 18: write a macro. Every proof in this file has the same shape: a goal `lo ≤ x ∧ x < hi`,
closed by splitting the `∧` and calling `omega` on each half. Name that shape once, as a tactic
`in_range`, and use it.
-/
namespace RangeChecks

-- >>> GAP s1 (rep): the tactic `in_range`: split the `∧`, then `omega` on every goal.
macro "in_range" : tactic => `(tactic| (constructor <;> omega))
-- <<< GAP s1

/-- An hour read from a clock, reduced modulo 24, is a valid hour. -/
theorem valid_hour (raw : Nat) : 0 ≤ raw % 24 ∧ raw % 24 < 24 := by
  -- >>> GAP g1 (rep): your tactic.
  in_range
  -- <<< GAP g1

/-- A minute one below a valid minute above 0 is a valid minute. -/
theorem valid_minute (m : Nat) (h1 : 0 < m) (h2 : m < 60) : 0 ≤ m - 1 ∧ m - 1 < 60 := by
  -- >>> GAP g2 (rep): your tactic.
  in_range
  -- <<< GAP g2

/-- `valid_hour` applies to the raw reading 30. -/
theorem valid_hour_witness : 0 ≤ 30 % 24 ∧ 30 % 24 < 24 := valid_hour 30

/-- `valid_minute` applies to minute 59. -/
theorem valid_minute_witness : 0 ≤ 59 - 1 ∧ 59 - 1 < 60 := valid_minute 59 (by decide) (by decide)

end RangeChecks
