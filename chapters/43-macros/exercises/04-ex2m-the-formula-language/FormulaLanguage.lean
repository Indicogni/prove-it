-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FormulaLanguage
Core (math) for lesson 43-04: propositional formulas as data, and their truth value under an
assignment. You give the file a language for formulas, so that one can be written as a logic text
writes it, with the usual conventions for leaving out parentheses. The course's hidden checks
write formulas in your language and compare them with the trees they should be.
-/
namespace FormulaLanguage

/-- Propositional formulas: numbered atoms, the constants true and false, and the connectives
not, and, or, implies. -/
inductive Formula where
  | var : Nat → Formula
  | tt : Formula
  | ff : Formula
  | not : Formula → Formula
  | and : Formula → Formula → Formula
  | or : Formula → Formula → Formula
  | imp : Formula → Formula → Formula

/-- The truth value of a formula when atom `n` has the truth value `v n`. -/
def Formula.eval (v : Nat → Bool) : Formula → Bool
  | Formula.var n => v n
  | Formula.tt => true
  | Formula.ff => false
  | Formula.not p => !(p.eval v)
  | Formula.and p q => p.eval v && q.eval v
  | Formula.or p q => p.eval v || q.eval v
  | Formula.imp p q => !(p.eval v) || q.eval v

-- >>> GAP s1 (core): the category `formula`, its productions at levels you choose for the README's conventions, `[prop| …]` and the rules.
-- GAP
-- <<< GAP s1

/-- De Morgan's law holds for the evaluator: "not (p and q)" has the truth value of
"not p or not q", under every assignment. -/
theorem not_and_eval (v : Nat → Bool) (p q : Formula) :
    (Formula.not (Formula.and p q)).eval v
      = (Formula.or (Formula.not p) (Formula.not q)).eval v := by
  -- >>> GAP g1 (core): unfold `Formula.eval` and finish the Boolean goal.
  sorry -- GAP
  -- <<< GAP g1

end FormulaLanguage
