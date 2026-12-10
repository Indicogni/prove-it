-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PropClose.Hidden

-- @lesson 44-05
/-- A projection three levels deep. -/
theorem deep_left (p q r s : Prop) : ((p ∧ q) ∧ r) ∧ s → s ∧ q := by
  prop_close

-- @lesson 44-05
/-- Regrouping a conjunction: every side of the goal is a side of a side of the hypothesis. -/
theorem regroup (p q r : Prop) : p ∧ (q ∧ r) → (p ∧ q) ∧ r := by
  prop_close

-- @lesson 44-03
/-- A conjunction among the hypotheses, and a goal with three parts. -/
theorem spread (p q r : Prop) : p → q ∧ r → r ∧ (p ∧ q) := by
  prop_close

-- @lesson 44-03
/-- Three hypotheses, used in the opposite order. -/
theorem three_hyps (p q r : Prop) : p → q → r → r ∧ q ∧ p := by
  prop_close

-- @lesson 44-03
/-- The same side twice. -/
theorem twice (p q : Prop) : p ∧ q → q ∧ p ∧ q := by
  prop_close

end PropClose.Hidden
