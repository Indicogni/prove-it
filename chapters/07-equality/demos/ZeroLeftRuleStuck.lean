-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroLeftRuleStuck
The optimiser rule `0 + e ⇒ e` on the expression tree of chapter 02, after `eval` has done its
part: is `0 + e.eval` the same as `e.eval` by computation?
-/
namespace ZeroLeftRuleStuck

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

example (e : Expr) : 0 + e.eval = e.eval := by rfl

end ZeroLeftRuleStuck
