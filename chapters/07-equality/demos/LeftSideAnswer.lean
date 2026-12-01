-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LeftSideAnswer
The optimiser rule `e * 1 ⇒ e` on chapter 02's expression tree. What does its left side compute
to, once nothing more computes? The `change` line is accepted only if the two statements compute
to the same thing. The proof stops there with `sorry`; this file proves nothing about the rule.
-/
namespace LeftSideAnswer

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

theorem left_side (e : Expr) : (Expr.mul e (Expr.num 1)).eval = e.eval := by
  change 0 + e.eval = e.eval -- @at c1
  sorry

end LeftSideAnswer
