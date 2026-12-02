-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace LetVM.Hidden
open LetVM

/-- `let subtotal := items * 150 in if subtotal < 1000 then subtotal else 1000`. -/
def capped : Expr :=
  Expr.letIn "subtotal" (Expr.bin Op.mul (Expr.var "items") (Expr.lit 150))
    (Expr.cond Cmp.lt (Expr.var "subtotal") (Expr.lit 1000) (Expr.var "subtotal") (Expr.lit 1000))

-- @lesson 22-01
#guard eval [("items", 3)] capped == 450

-- @lesson 22-01
#guard exec (compile capped) ([("items", 9)], []) == some ([("items", 9)], [1000])

/-- The compiler statement at a rule with a `let`, on fields that already hold the same name. -/
-- @lesson 08-04
theorem shadowed :
    exec (compile capped) ([("subtotal", 5), ("items", 3)], [7]) =
      some ([("subtotal", 5), ("items", 3)], [450, 7]) := by
  rw [compile_correct]
  rfl

end LetVM.Hidden
