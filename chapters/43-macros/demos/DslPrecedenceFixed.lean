-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DslPrecedenceFixed
Lesson 43-04: the formula language of `DslPrecedence.lean` with one line changed: the numeral
rule is declared at level `max`. How Lean now reads three formulas, printed with field notation
off. Outputs pinned with `#guard_msgs`.
-/
namespace DslPrecedenceFixed

/-- Formulas with numbered atoms, negation and disjunction. -/
inductive Formula where
  | var : Nat → Formula
  | not : Formula → Formula
  | or : Formula → Formula → Formula

declare_syntax_cat formula
syntax:max num : formula
syntax:max "¬" formula:max : formula
syntax:30 formula:31 " ∨ " formula:30 : formula
syntax "(" formula ")" : formula
syntax "[prop| " formula "]" : term

macro_rules
  | `([prop| $n:num]) => `(Formula.var $n)
  | `([prop| ¬ $p]) => `(Formula.not [prop| $p])
  | `([prop| $p ∨ $q]) => `(Formula.or [prop| $p] [prop| $q])
  | `([prop| ($p)]) => `([prop| $p])

/-- info: Formula.or (Formula.not (Formula.var 0)) (Formula.var 1) : Formula -/
#guard_msgs in
set_option pp.fieldNotation false in
#check [prop| ¬ 0 ∨ 1]

/-- info: Formula.not (Formula.or (Formula.var 0) (Formula.var 1)) : Formula -/
#guard_msgs in
set_option pp.fieldNotation false in
#check [prop| ¬ (0 ∨ 1)]

/-- info: Formula.or (Formula.var 0) (Formula.or (Formula.var 1) (Formula.var 2)) : Formula -/
#guard_msgs in
set_option pp.fieldNotation false in
#check [prop| 0 ∨ 1 ∨ 2]

end DslPrecedenceFixed
