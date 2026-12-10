-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A teammate's rule for `not_before`, added after yours, so it is tried first: it settles two
-- clock times written as numerals by computing, and fails on any goal with a variable, so each of
-- those falls back to your rules.
macro_rules
  | `(tactic| not_before) => `(tactic| (unfold Before; decide))

namespace Before.Hidden

-- @lesson 43-02
/-- The notation's level: two comparisons joined by `∧`. -/
theorem two_steps (h : Nat) : (h, 10) ≺ (h, 20) ∧ (h, 20) ≺ (h + 1, 0) := by
  constructor <;> before

-- @lesson 43-02
/-- The notation's level: `¬` applied to a comparison. -/
theorem noon_not_before : ¬ (12, 0) ≺ (11, 59) := by
  not_before

-- @lesson 43-03
/-- `before` on times the file never mentions. -/
theorem morning_evening : (6, 45) ≺ (18, 5) := by
  before

-- @lesson 43-03
/-- `before` with a variable hour. -/
theorem last_minute (h : Nat) : (h, 59) ≺ (h + 1, 0) := by
  before

-- @lesson 43-03
/-- `before` from a hypothesis about the minutes. -/
theorem later_minute (h m m' : Nat) (hm : m < m') : (h, m) ≺ (h, m') := by
  before

-- @lesson 43-03
/-- `not_before` with variables. -/
theorem same_time_out (h m : Nat) : ¬ (h, m) ≺ (h, m) := by
  not_before

-- @lesson 43-03
/-- `not_before` when the facts come from another comparison. -/
theorem early_out (t : Nat × Nat) (h : t ≺ (8, 0)) : ¬ (9, 15) ≺ t := by
  not_before

-- @lesson 43-03
/-- The teammate's rule at work, on two times written as numerals. -/
theorem teammate_numerals : ¬ (23, 30) ≺ (7, 15) := by
  not_before

-- @lesson 43-03
/-- After the teammate's rule, your rules still serve the goals it does not cover. -/
theorem teammate_fallback (h : Nat) : ¬ (h + 1, 0) ≺ (h, 59) := by
  not_before

-- @lesson 43-05
/-- `hour_le` applies: its hypothesis can be met. -/
theorem hour_le_witness : (9, 30).1 ≤ (10, 0).1 :=
  hour_le (9, 30) (10, 0) (by unfold Before; decide)

-- @lesson 43-05
/-- `not_back` applies: its hypothesis can be met. -/
theorem not_back_witness : ¬ Before (10, 0) (9, 30) :=
  not_back (9, 30) (10, 0) (by unfold Before; decide)

end Before.Hidden
