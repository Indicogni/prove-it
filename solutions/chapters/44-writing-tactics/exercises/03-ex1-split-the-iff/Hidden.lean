-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SplitIff.Hidden

-- @lesson 44-03
/-- The goals are named: `mpr` can be closed first, by name. -/
theorem imp_iff_imp (p q : Prop) : (p → q) ↔ (p → q) := by
  split_iff
  case mpr =>
    intro h
    exact h
  case mp =>
    intro h
    exact h

-- @lesson 44-03
/-- `mp` is the left-to-right goal: here it needs the left half of `p ∧ q`. -/
theorem and_self_iff' (p : Prop) : p ∧ p ↔ p := by
  split_iff
  case mp =>
    intro h
    exact h.1
  case mpr =>
    intro h
    exact ⟨h, h⟩

-- @lesson 44-03
/-- An `↔` whose sides are themselves `↔` statements: only the outer one is split. -/
theorem iff_iff_iff (p q : Prop) : (p ↔ q) ↔ (p ↔ q) := by
  split_iff
  case mp =>
    intro h
    exact h
  case mpr =>
    intro h
    exact h

end SplitIff.Hidden
