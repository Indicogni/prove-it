-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RefineVM.Hidden
open RefineVM

/-- A shipping rule: 499 cents when the cart total is below 5000 cents, otherwise free. -/
def shipping : Expr := Expr.cond Cmp.lt (Expr.var "cart_total") (Expr.lit 5000) (Expr.lit 499) (Expr.lit 0)

-- @lesson 25-01
#guard abs #[] == []

-- @lesson 25-01
#guard abs #[1, 2, 3] == [3, 2, 1]

-- @lesson 25-01
#guard abs (#[4, 5].push 6) == [6, 5, 4]

-- @lesson 20-03
#guard run [("cart_total", 4200)] (compile shipping).toArray == some 499

/-- The payoff, at a rule no part of the file uses. -/
-- @lesson 25-02
theorem shipping_runs (env : Env) :
    run env (compile shipping).toArray = some (eval env shipping) :=
  run_correct env shipping

/-- The refinement on code that runs out of values: both machines fail. -/
-- @lesson 25-01
theorem underflow_fails : run [] #[Instr.push 1, Instr.bin Op.add] = none := by
  rw [run_refines]
  rfl

/-- The refinement on code that leaves two values: neither answers. -/
-- @lesson 25-01
theorem two_values_fail : run [] #[Instr.push 1, Instr.push 2] = none := by
  rw [run_refines]
  rfl

/-- The program square, from an array stack that already holds a value. -/
-- @lesson 25-02
theorem square_on_a_busy_stack (env : Env) :
    (execA env [Instr.push 1, Instr.bin Op.add] #[7]).map abs =
      exec env [Instr.push 1, Instr.bin Op.add] [7] := by
  rw [exec_square]
  rfl

end RefineVM.Hidden
