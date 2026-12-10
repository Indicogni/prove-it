-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PropFormula
Lesson 43-04: a small language of propositional formulas inside Lean. `Formula` is the data,
`Formula.eval` computes a formula's truth value from a truth value for each numbered atom, and the
syntax category `formula` with the bracket `[prop| …]` lets you write a formula the way a logic
text does. The file says nothing about whether a formula is a tautology for every assignment;
that is the job of the `reflect` capstone and lesson 44-04.
-/
namespace PropFormula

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
syntax:25 formula:26 " → " formula:25 : formula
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
  | `([prop| $p → $q]) => `(Formula.imp [prop| $p] [prop| $q])
  | `([prop| ($p)]) => `([prop| $p])

/-- info: Formula.imp (Formula.and (Formula.var 0) (Formula.var 1)) (Formula.var 0) : Formula -/
#guard_msgs in
set_option pp.fieldNotation false in
#check [prop| 0 ∧ 1 → 0]

/-- A formula named once and used inside other formulas. -/
def bothAtoms : Formula := [prop| 0 ∧ 1]

/-- info: Formula.or bothAtoms Formula.tt : Formula -/
#guard_msgs in
set_option pp.fieldNotation false in
#check [prop| bothAtoms ∨ ⊤]

/-- With every atom false, is `0 → 0` true? -/
example : [prop| 0 → 0].eval (fun _ => false) = true := rfl

/-- With atom 1 true and every other atom false, what is `0 ∨ 1`? -/
example : [prop| 0 ∨ 1].eval (fun n => n == 1) = true := rfl

set_option pp.fieldNotation false in
/-- Is `0 ∨ ¬ 0` true for every assignment `v`? Read the goal after the first step: where did the
brackets go? -/
theorem zero_or_not_zero (v : Nat → Bool) : [prop| 0 ∨ ¬ 0].eval v = true := by
  simp only [Formula.eval] -- @at e1
  cases v 0 <;> rfl -- @at e2

end PropFormula
