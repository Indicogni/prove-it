-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SoundPass
Stretch item for chapter 08 (lesson 08-03). Gate 07 proved rewrite rules of a peephole optimiser
sound one at a time, at the root of an expression. An optimiser pass applies a rule at every node
of the tree, from the leaves up. This file proves that such a pass keeps the value of every
expression whenever its rule does, and then uses that theorem for rule A2 of gate 07.
-/
namespace SoundPass

/-- An arithmetic expression, as in chapter 02 and gate 07: a number, a sum, or a product. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/-- The number an expression stands for. -/
def Expr.eval : Expr → Nat
  | Expr.num n => n
  | Expr.add a b => a.eval + b.eval
  | Expr.mul a b => a.eval * b.eval

/-- Rule A2 of gate 07 at the root, `a * (b + c) ⇒ a * b + a * c`; every other shape is left as
it is. Each shape of expression has its own row. -/
def distribStep : Expr → Expr
  | Expr.num n => Expr.num n
  | Expr.add a b => Expr.add a b
  | Expr.mul a (Expr.num n) => Expr.mul a (Expr.num n)
  | Expr.mul a (Expr.add b c) => Expr.add (Expr.mul a b) (Expr.mul a c)
  | Expr.mul a (Expr.mul b c) => Expr.mul a (Expr.mul b c)

/-- The pass: rewrite both children first, then apply `step` to the node built from the results. -/
def simplify (step : Expr → Expr) : Expr → Expr
  | Expr.num n => step (Expr.num n)
  | Expr.add a b => step (Expr.add (simplify step a) (simplify step b))
  | Expr.mul a b => step (Expr.mul (simplify step a) (simplify step b))

/-- Rule A2 at the root keeps the value of every expression. -/
theorem eval_distribStep (e : Expr) : (distribStep e).eval = e.eval := by
  -- >>> GAP g1 (stretch): one case per shape of `e`, and inside `mul`, one per shape of the right operand.
  cases e with
  | num n => rfl
  | add a b => rfl
  | mul a b =>
    cases b with
    | num n => rfl
    | add b c =>
      show a.eval * b.eval + a.eval * c.eval = a.eval * (b.eval + c.eval)
      rw [Nat.mul_add]
    | mul b c => rfl
  -- <<< GAP g1

/-- A pass whose rule keeps the value at the root keeps the value of the whole expression. -/
theorem eval_simplify (step : Expr → Expr) (hstep : ∀ e, (step e).eval = e.eval) (e : Expr) :
    (simplify step e).eval = e.eval := by
  -- >>> GAP g2 (stretch): induction on `e`, one hypothesis per child.
  induction e with
  | num n => rw [simplify, hstep]
  | add a b iha ihb => rw [simplify, hstep, Expr.eval, Expr.eval, iha, ihb]
  | mul a b iha ihb => rw [simplify, hstep, Expr.eval, Expr.eval, iha, ihb]
  -- <<< GAP g2

/-- The pass that applies rule A2 everywhere keeps the value: the two theorems together. -/
theorem eval_expand (e : Expr) : (simplify distribStep e).eval = e.eval :=
  eval_simplify distribStep eval_distribStep e

end SoundPass
