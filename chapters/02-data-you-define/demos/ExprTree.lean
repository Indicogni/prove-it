-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExprTree
An arithmetic expression as a tree: a number, or two expressions joined by `+` or `*`. Which tree
is `2 + 3 * 4`, and how does Lean print it?
-/
namespace ExprTree

/-- An arithmetic expression: a number, a sum of two expressions, or a product of two. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/--
info: ExprTree.Expr.add (ExprTree.Expr.num 2) (ExprTree.Expr.mul (ExprTree.Expr.num 3) (ExprTree.Expr.num 4))
-/
#guard_msgs in
#eval Expr.add (Expr.num 2) (Expr.mul (Expr.num 3) (Expr.num 4))

/-- info: ExprTree.Expr.add (a b : Expr) : Expr -/
#guard_msgs in
#check Expr.add

end ExprTree
