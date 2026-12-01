-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChangeProbe
The goal of lesson 07-01's worked theorem `eval_add_zero`, probed with `change`. Which of these
statements does the goal compute to, and which one does Lean refuse?
-/
namespace ChangeProbe

/-- An arithmetic expression, as in chapter 02: a number, a sum, or a product. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/-- The number an expression stands for. -/
def Expr.eval (e : Expr) : Nat :=
  match e with
  | Expr.num n => n
  | Expr.add a b => a.eval + b.eval
  | Expr.mul a b => a.eval * b.eval

example (e : Expr) : (Expr.add e (Expr.num 0)).eval = e.eval := by
  change e.eval = e.eval
  rfl

/--
error: 'change' tactic failed, pattern
  0 + e.eval = e.eval
is not definitionally equal to target
  (e.add (Expr.num 0)).eval = e.eval
-/
#guard_msgs in
example (e : Expr) : (Expr.add e (Expr.num 0)).eval = e.eval := by
  change 0 + e.eval = e.eval
  rfl

end ChangeProbe
