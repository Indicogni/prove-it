-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FormulaArrow.Hidden

-- @lesson 43-04
/-- A chain of arrows groups to the right. -/
theorem arrows_group_right :
    [prop| 0 → 1 → 0] = Formula.imp (Formula.var 0) (Formula.imp (Formula.var 1) (Formula.var 0)) :=
  rfl

-- @lesson 43-04
/-- `∧` takes its arguments before `→` does, on both sides. -/
theorem and_before_arrow :
    [prop| 0 ∧ 1 → 1 ∧ 0] =
      Formula.imp (Formula.and (Formula.var 0) (Formula.var 1))
        (Formula.and (Formula.var 1) (Formula.var 0)) :=
  rfl

-- @lesson 43-04
/-- `∨` takes its arguments before `→` does. -/
theorem or_before_arrow :
    [prop| 0 → 1 ∨ ⊥] = Formula.imp (Formula.var 0) (Formula.or (Formula.var 1) Formula.ff) :=
  rfl

-- @lesson 43-04
/-- Parentheses can still group an arrow to the left, and `¬` still takes only an atom. -/
theorem parens_and_not :
    [prop| (0 → 1) → ¬ 0] =
      Formula.imp (Formula.imp (Formula.var 0) (Formula.var 1)) (Formula.not (Formula.var 0)) :=
  rfl

-- @lesson 43-04
/-- An arrow between two formulas named in Lean. -/
theorem arrow_between_names (p q : Formula) : [prop| p → q → p] = Formula.imp p (Formula.imp q p) :=
  rfl

end FormulaArrow.Hidden
