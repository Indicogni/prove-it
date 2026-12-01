-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace EvalExpr.Hidden

/-- `((1 + 2) * (3 + 4)) * 5 + 6`: a deeper tree, built only here. Its value is 21 ⋅ 5 + 6. -/
def deep : Expr :=
  Expr.add
    (Expr.mul (Expr.mul (Expr.add (Expr.num 1) (Expr.num 2)) (Expr.add (Expr.num 3) (Expr.num 4)))
      (Expr.num 5))
    (Expr.num 6)

-- A number on its own stands for itself.
-- @lesson 02-03
#guard (Expr.num 7).eval == 7

-- 2 + 3 * 4: the product is computed first, because it is the subtree.
-- @lesson 02-03
#guard twoPlusThreeTimesFour.eval == 14

-- (2 + 3) * 4: the sum is computed first, because it is the subtree.
-- @lesson 02-03
#guard twoPlusThreeTimesFourBracketed.eval == 20

-- A tree that leans to the left: 1 + 2 + 3 + 4.
-- @lesson 02-03
#guard leaningSum.eval == 10

-- The deeper tree, with products of sums inside a sum.
-- @lesson 02-03
#guard deep.eval == 111

-- A product with zero inside it is zero, however large the other side.
-- @lesson 02-03
#guard (Expr.mul (Expr.num 0) deep).eval == 0

-- A number on its own is one node.
-- @lesson 02-03
#guard (Expr.num 7).size == 1

-- 2 + 3 * 4 has five nodes: add, num 2, mul, num 3, num 4.
-- @lesson 02-03
#guard twoPlusThreeTimesFour.size == 5

-- 1 + 2 + 3 + 4 has seven nodes: three add nodes and four numbers.
-- @lesson 02-03
#guard leaningSum.size == 7

-- The deeper tree has eleven nodes: six numbers and five operations.
-- @lesson 02-03
#guard deep.size == 11

end EvalExpr.Hidden
