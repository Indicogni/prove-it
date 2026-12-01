-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BuildTheTree.Hidden

-- The hidden checks compare trees with `==`, which lesson 02-05 explains.
deriving instance BEq for Expr

/-- What a tree means as a number: the job of `eval` in lesson 02-03. -/
def value (e : Expr) : Nat :=
  match e with
  | Expr.num n => n
  | Expr.add a b => value a + value b
  | Expr.mul a b => value a * value b

/-- The tree the task asks for. -/
def expected : Expr := Expr.mul (Expr.num 2) (Expr.add (Expr.num 3) (Expr.num 4))

-- Your tree means the number 2 * (3 + 4) = 14: the sum is inside the product.
-- @lesson 02-02
#guard value answer == 14

-- Your tree is exactly 2 * (3 + 4): a product at the top, the number 2 on its left, and the sum
-- of 3 and 4, in that order, on its right.
-- @lesson 02-02
#guard answer == expected

end BuildTheTree.Hidden
