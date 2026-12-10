-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FormulaArrow
Warm-up for lesson 43-04: the formula language of the lesson with one production missing, the
arrow `→` for "implies". The data type already has `Formula.imp` and `Formula.eval` already
computes it; the parser does not know the arrow yet. The course's hidden checks write formulas
with your arrow next to `∧`, `∨` and parentheses.
-/
namespace FormulaArrow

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

declare_syntax_cat formula
syntax:max num : formula
syntax:max ident : formula
syntax:max "⊤" : formula
syntax:max "⊥" : formula
syntax:max "¬" formula:max : formula
syntax:35 formula:36 " ∧ " formula:35 : formula
syntax:30 formula:31 " ∨ " formula:30 : formula
syntax "(" formula ")" : formula
syntax "[prop| " formula "]" : term

macro_rules
  | `([prop| $n:num]) => `(Formula.var $n)
  | `([prop| $x:ident]) => `($x)
  | `([prop| ⊤]) => `(Formula.tt)
  | `([prop| ⊥]) => `(Formula.ff)
  | `([prop| ¬ $p]) => `(Formula.not [prop| $p])
  | `([prop| $p ∧ $q]) => `(Formula.and [prop| $p] [prop| $q])
  | `([prop| $p ∨ $q]) => `(Formula.or [prop| $p] [prop| $q])
  | `([prop| ($p)]) => `([prop| $p])

-- >>> GAP s1 (warm-up): the production for `→`, looser than every other connective and chaining to the right, and its rule.
syntax:25 formula:26 " → " formula:25 : formula

macro_rules
  | `([prop| $p → $q]) => `(Formula.imp [prop| $p] [prop| $q])
-- <<< GAP s1

/-- An implication whose two sides are the same formula is true under every assignment. -/
theorem imp_self (v : Nat → Bool) (p : Formula) : (Formula.imp p p).eval v = true := by
  -- >>> GAP g1 (warm-up): unfold `Formula.eval` and finish the Boolean goal.
  simp [Formula.eval]
  -- <<< GAP g1

end FormulaArrow
