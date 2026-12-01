-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BuildTheTree
The arithmetic expression 2 * (3 + 4), written as a tree of `Expr` constructors. You write one
value. Nothing is computed: the tree records the shape of the expression.
-/
namespace BuildTheTree

/-- An arithmetic expression: a number, a sum of two expressions, or a product of two. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/-- The expression 2 + 3 * 4, for comparison. The product is worked out first, so it is a subtree
of the sum. -/
def twoPlusProduct : Expr := Expr.add (Expr.num 2) (Expr.mul (Expr.num 3) (Expr.num 4))

/-- The expression 2 * (3 + 4), as a tree of constructors. -/
def answer : Expr :=
  -- >>> GAP g1 (warm-up): the tree of 2 * (3 + 4), built from Expr.num, Expr.add and Expr.mul
  Expr.mul (Expr.num 2) (Expr.add (Expr.num 3) (Expr.num 4))
  -- <<< GAP g1

end BuildTheTree
