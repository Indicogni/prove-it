-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DslMissingRule
Lesson 43-04: the formula language of `DslPrecedenceFixed.lean` with one `macro_rules` alternative
left out, the one for `∨`. The production for `∨` is still declared, so the parser reads
`0 ∨ 1`. What does Lean report when it tries to turn that formula into a term, and which syntax
does the message name? Outputs pinned with `#guard_msgs`.
-/
namespace DslMissingRule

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
  | `([prop| ($p)]) => `([prop| $p])

/-- info: Formula.not (Formula.var 0) : Formula -/
#guard_msgs in
set_option pp.fieldNotation false in
#check [prop| ¬ 0]

/--
error: elaboration function for `DslMissingRule.«term[prop|_]»` has not been implemented
  [prop| 0 ∨ 1]
-/
#guard_msgs in
#check [prop| 0 ∨ 1]

/--
error: elaboration function for `DslMissingRule.«term[prop|_]»` has not been implemented
  [prop| 0 ∨ 1]
-/
#guard_msgs in
#check [prop| ¬ (0 ∨ 1)]

end DslMissingRule
