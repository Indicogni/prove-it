-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DslPrecedence
Lesson 43-04: a cut-down formula language: numerals as atoms, `¬` at level `max` asking for a
`max` formula after it, `∨` at level 30, parentheses, and `[prop| …]` to use it as a term. The
numeral rule is declared without a level. The sidecar `DslPrecedence.check.toml` records what
Lean reports for `[prop| ¬ 0 ∨ 1]`; `DslPrecedenceFixed.lean` changes one line.
-/
namespace DslPrecedence

/-- Formulas with numbered atoms, negation and disjunction. -/
inductive Formula where
  | var : Nat → Formula
  | not : Formula → Formula
  | or : Formula → Formula → Formula

declare_syntax_cat formula
syntax num : formula
syntax:max "¬" formula:max : formula
syntax:30 formula:31 " ∨ " formula:30 : formula
syntax "(" formula ")" : formula
syntax "[prop| " formula "]" : term

macro_rules
  | `([prop| $n:num]) => `(Formula.var $n)
  | `([prop| ¬ $p]) => `(Formula.not [prop| $p])
  | `([prop| $p ∨ $q]) => `(Formula.or [prop| $p] [prop| $q])
  | `([prop| ($p)]) => `([prop| $p])

#check [prop| ¬ 0 ∨ 1]

end DslPrecedence
