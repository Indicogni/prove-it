-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FormulaLanguage.Hidden

-- @lesson 43-04
/-- A numeral `n` is the atom `pₙ` (`Formula.var n`), and `⊤` and `⊥` are the constants. -/
theorem atoms_and_constants :
    [prop| 0 ∨ ⊤ ∨ ⊥] = Formula.or (Formula.var 0) (Formula.or Formula.tt Formula.ff) :=
  rfl

-- @lesson 43-04
/-- `∧` takes its arguments before `∨` does, on either side. -/
theorem and_before_or :
    [prop| 0 ∧ 1 ∨ 2 ∧ 3] =
      Formula.or (Formula.and (Formula.var 0) (Formula.var 1))
        (Formula.and (Formula.var 2) (Formula.var 3)) :=
  rfl

-- @lesson 43-04
/-- A chain of arrows groups to the right, and `∨` takes its arguments before `→`. -/
theorem arrows_right :
    [prop| 0 ∨ 1 → 2 → 0] =
      Formula.imp (Formula.or (Formula.var 0) (Formula.var 1))
        (Formula.imp (Formula.var 2) (Formula.var 0)) :=
  rfl

-- @lesson 43-04
/-- A chain of `∧` groups to the right, and so does a chain of `∨`. -/
theorem chains_right :
    [prop| 0 ∧ 1 ∧ 2 ∨ 3 ∨ 4] =
      Formula.or (Formula.and (Formula.var 0) (Formula.and (Formula.var 1) (Formula.var 2)))
        (Formula.or (Formula.var 3) (Formula.var 4)) :=
  rfl

-- @lesson 43-04
/-- `¬` takes the smallest formula after it. -/
theorem not_binds_tightest :
    [prop| ¬ 0 ∧ ¬ ¬ 1] =
      Formula.and (Formula.not (Formula.var 0)) (Formula.not (Formula.not (Formula.var 1))) :=
  rfl

-- @lesson 43-04
/-- Parentheses override the levels. -/
theorem parens_override :
    [prop| ¬ (0 ∨ 1) ∧ (2 → 3)] =
      Formula.and (Formula.not (Formula.or (Formula.var 0) (Formula.var 1)))
        (Formula.imp (Formula.var 2) (Formula.var 3)) :=
  rfl

-- @lesson 43-04
/-- A name stands for the whole Lean formula of that name, as a schematic letter such as φ does
in a logic text, after `¬` too. -/
theorem names_are_formulas (p q : Formula) :
    [prop| ¬ p ∨ q → p] = Formula.imp (Formula.or (Formula.not p) q) p :=
  rfl

end FormulaLanguage.Hidden
