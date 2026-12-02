-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace StackVM.Hidden
open StackVM

/-- A shipping rule: 499 cents when the cart total is below 5000 cents, otherwise free. -/
def shipping : Expr := Expr.cond Cmp.lt (Expr.var "cart_total") (Expr.lit 5000) (Expr.lit 499) (Expr.lit 0)

/-- A handling fee with a part that folds: `items * (100 + 50)`. -/
def handling : Expr := Expr.bin Op.mul (Expr.var "items") (Expr.bin Op.add (Expr.lit 100) (Expr.lit 50))

-- @lesson 22-01
#guard eval [("cart_total", 4200)] shipping == 499

-- @lesson 22-01
#guard exec [("cart_total", 6100)] (compile shipping) [] == some [0]

-- @lesson 25-01
#guard optimize handling == Expr.bin Op.mul (Expr.var "items") (Expr.lit 150)

/-- The compiler statement, used on a stack that already holds other values. -/
-- @lesson 08-04
theorem shipping_on_a_busy_stack :
    exec [("cart_total", 4200)] (compile shipping) [7, 8] = some [499, 7, 8] := by
  rw [compile_correct]
  rfl

/-- The generalized statement, used to run two compiled rules one after the other. -/
-- @lesson 08-04
theorem two_rules_in_a_row (env : Env) (a b : Expr) (stk : Stack) :
    exec env (compile a ++ compile b) stk = some (eval env b :: eval env a :: stk) := by
  rw [compile_exec, compile_correct]

/-- The pipeline, at a rule the optimizer changes. -/
-- @lesson 25-01
theorem handling_pipeline (env : Env) :
    exec env (compile (optimize handling)) [] = some [eval env handling] :=
  pipeline_correct env handling []

/-- The optimizer, at a rule with a dead branch. -/
-- @lesson 25-01
theorem dead_branch (env : Env) (t e : Expr) :
    eval env (optimize (Expr.cond Cmp.le (Expr.lit 3) (Expr.lit 3) t e)) = eval env t := by
  rw [optimize_sound]
  rfl

end StackVM.Hidden
