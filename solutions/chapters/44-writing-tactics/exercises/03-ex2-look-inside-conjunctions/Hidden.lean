-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace HypAnd.Hidden

-- @lesson 44-03
/-- The left half of a conjunction. -/
theorem left_half (p q : Prop) (h : p ∧ q) : p := by
  hyp_and

-- @lesson 44-03
/-- The right half, with other hypotheses in the way. -/
theorem right_half (p q r : Prop) (hr : r) (h : p ∧ q) (hp : p) : q := by
  hyp_and

-- @lesson 44-03
/-- A half that is itself a conjunction. -/
theorem nested_half (p q r : Prop) (h : (p ∧ q) ∧ r) : p ∧ q := by
  hyp_and

end HypAnd.Hidden
