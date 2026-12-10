-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FormulaTrees
Lesson 43-04, read-the-proof-state item 43-04-st: the formula language of `PropFormula.lean`, and
three theorems stated with it, each with an anchor on its first step. Before that step, the goal
shows the `Formula` value that each bracket became; after it, the Boolean expression that value
computes. Which tree did the parser build each time? The file proves three equalities of truth
values and nothing about other formulas.
-/
namespace FormulaTrees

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

set_option pp.fieldNotation false in
/-- `0 ∨ 1 ∧ 2` against `2 ∧ 1 ∨ 0`. Read the goal before the first step: which connective is at
the root of each side? -/
theorem or_and_swap (v : Nat → Bool) : [prop| 0 ∨ 1 ∧ 2].eval v = [prop| 2 ∧ 1 ∨ 0].eval v := by
  simp only [Formula.eval] -- @at t1
  cases v 0 <;> cases v 1 <;> cases v 2 <;> rfl

set_option pp.fieldNotation false in
/-- Two arrows in a row against one arrow after `∧`. Which way did the arrows group? -/
theorem curry (v : Nat → Bool) : [prop| 0 → 1 → 2].eval v = [prop| 0 ∧ 1 → 2].eval v := by
  simp only [Formula.eval] -- @at t2
  cases v 0 <;> cases v 1 <;> cases v 2 <;> rfl

set_option pp.fieldNotation false in
/-- `¬ 0 ∧ 1` against `1 ∧ ¬ 0`. How much does `¬` take? -/
theorem not_and_swap (v : Nat → Bool) : [prop| ¬ 0 ∧ 1].eval v = [prop| 1 ∧ ¬ 0].eval v := by
  simp only [Formula.eval] -- @at t3
  cases v 0 <;> cases v 1 <;> rfl

end FormulaTrees
