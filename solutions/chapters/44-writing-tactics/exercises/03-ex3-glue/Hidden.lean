-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Glue.Hidden

-- @lesson 44-03
/-- A leaf three conjunctions deep, on both sides. -/
theorem deep_reverse (p q r s : Prop) : p ∧ (q ∧ (r ∧ s)) → s ∧ (r ∧ (q ∧ p)) := by
  glue

-- @lesson 44-03
/-- Arrows inside the goal, after a split. -/
theorem pair_of (p q : Prop) : p → q → (p ∧ q) ∧ (q ∧ p) := by
  glue

-- @lesson 44-03
/-- An arrow under a conjunction: each half introduces its own hypothesis. -/
theorem split_then_intro (p q : Prop) : (p → p) ∧ (q ∧ p → p) := by
  glue

-- @lesson 44-03
/-- Hypotheses behind `Both`, nested. -/
theorem both_nested (p q r : Prop) : Both (Both p q) r → q ∧ r := by
  glue

-- @lesson 44-03
/-- A hypothesis that is used whole, next to one that is taken apart. -/
theorem whole_and_part (p q r : Prop) : (p ∧ q) → r → r ∧ (p ∧ q) ∧ q := by
  glue

-- @lesson 44-03
/-- A conjunction behind `Both` in the goal: it must be unfolded before it can be split. -/
theorem both_goal (p q : Prop) : p → q → Both q p := by
  glue

end Glue.Hidden
