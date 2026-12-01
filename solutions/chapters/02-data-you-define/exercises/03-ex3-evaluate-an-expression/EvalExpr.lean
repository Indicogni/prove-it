-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvalExpr
Stretch for lesson 02-03: give the expression trees of lesson 02-02 a meaning. You write two
functions by structural recursion: the number a tree stands for, and how many constructors it has.
It leaves out subtraction, division, variables and parsing text into trees.
-/
namespace EvalExpr

/-- An arithmetic expression: a number, a sum of two expressions, or a product of two. A
constructor only records its pieces; building `Expr.add a b` adds nothing. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/-- `2 + 3 * 4`. The product is a subtree of the sum, because `*` binds tighter than `+`. -/
def twoPlusThreeTimesFour : Expr :=
  Expr.add (Expr.num 2) (Expr.mul (Expr.num 3) (Expr.num 4))

/-- `(2 + 3) * 4`. The brackets make the sum a subtree of the product. -/
def twoPlusThreeTimesFourBracketed : Expr :=
  Expr.mul (Expr.add (Expr.num 2) (Expr.num 3)) (Expr.num 4)

/-- `1 + 2 + 3 + 4`, grouped from the left as `((1 + 2) + 3) + 4`: a tree that leans one way. -/
def leaningSum : Expr :=
  Expr.add (Expr.add (Expr.add (Expr.num 1) (Expr.num 2)) (Expr.num 3)) (Expr.num 4)

/-- The number an expression stands for: a number is itself, a sum adds the values of its two
parts, a product multiplies them. -/
def Expr.eval (e : Expr) : Nat :=
  -- >>> GAP g1 (stretch): one row per constructor; each row says what that kind of node means.
  match e with
  | Expr.num n => n
  | Expr.add a b => a.eval + b.eval
  | Expr.mul a b => a.eval * b.eval
  -- <<< GAP g1

/-- How many constructors the tree has: every `num`, `add` and `mul` node counts once. -/
def Expr.size (e : Expr) : Nat :=
  -- >>> GAP g2 (stretch): one row per constructor; a node counts itself and the nodes below it.
  match e with
  | Expr.num _ => 1
  | Expr.add a b => a.size + b.size + 1
  | Expr.mul a b => a.size + b.size + 1
  -- <<< GAP g2

end EvalExpr
