-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace OptimiserRules.Hidden
open OptimiserRules

/-! Each rule applied to concrete expressions, and the two sides evaluated by compiled code with
`#guard`. The statement lock already gives the theorems at any instance; these checks add the
concrete reading (both sides of a rule compute to the same number on a real expression tree)
and fail if `Expr.eval` itself was changed, which the definition-body check also catches. No
locked theorem has a hypothesis, so there is no witness to supply. -/

/-- Rule A1 at `3 * 4`, and at a product whose operands are themselves sums. -/
-- @lesson 07-02
theorem mul_comm_at_numbers :
    (Expr.mul (Expr.num 3) (Expr.num 4)).eval = (Expr.mul (Expr.num 4) (Expr.num 3)).eval :=
  eval_mul_comm (Expr.num 3) (Expr.num 4)

-- @lesson 07-02
theorem mul_comm_at_sums :
    (Expr.mul (Expr.add (Expr.num 1) (Expr.num 2)) (Expr.num 5)).eval =
      (Expr.mul (Expr.num 5) (Expr.add (Expr.num 1) (Expr.num 2))).eval :=
  eval_mul_comm _ _

-- @lesson 07-02
#guard (Expr.mul (Expr.num 3) (Expr.num 4)).eval == (Expr.mul (Expr.num 4) (Expr.num 3)).eval

/-- Rule A2 at `3 * (4 + 5)`. -/
-- @lesson 07-02
theorem distrib_at_numbers :
    (Expr.mul (Expr.num 3) (Expr.add (Expr.num 4) (Expr.num 5))).eval =
      (Expr.add (Expr.mul (Expr.num 3) (Expr.num 4)) (Expr.mul (Expr.num 3) (Expr.num 5))).eval :=
  eval_distrib (Expr.num 3) (Expr.num 4) (Expr.num 5)

-- @lesson 07-02
#guard (Expr.mul (Expr.num 3) (Expr.add (Expr.num 4) (Expr.num 5))).eval == 27

-- @lesson 07-02
#guard (Expr.add (Expr.mul (Expr.num 3) (Expr.num 4)) (Expr.mul (Expr.num 3) (Expr.num 5))).eval == 27

/-- Rule A3 at `2 * 7 + (6 * 7 + 3)`. -/
-- @lesson 07-05
theorem factor_at_numbers :
    (Expr.add (Expr.mul (Expr.num 2) (Expr.num 7))
        (Expr.add (Expr.mul (Expr.num 6) (Expr.num 7)) (Expr.num 3))).eval =
      (Expr.add (Expr.mul (Expr.add (Expr.num 2) (Expr.num 6)) (Expr.num 7)) (Expr.num 3)).eval :=
  eval_factor (Expr.num 2) (Expr.num 6) (Expr.num 7) (Expr.num 3)

-- @lesson 07-05
#guard (Expr.add (Expr.mul (Expr.add (Expr.num 2) (Expr.num 6)) (Expr.num 7)) (Expr.num 3)).eval == 59

/-- Rule B1 at an expression that is itself a product. -/
-- @lesson 07-05
theorem double_at_product :
    (Expr.add (Expr.mul (Expr.num 3) (Expr.num 4)) (Expr.mul (Expr.num 3) (Expr.num 4))).eval =
      (Expr.mul (Expr.num 2) (Expr.mul (Expr.num 3) (Expr.num 4))).eval :=
  eval_double (Expr.mul (Expr.num 3) (Expr.num 4))

-- @lesson 07-05
#guard (Expr.mul (Expr.num 2) (Expr.mul (Expr.num 3) (Expr.num 4))).eval == 24

/-- Rule B2 at `(5 + 1) * 4`. -/
-- @lesson 07-05
theorem shift_at_numbers :
    (Expr.mul (Expr.add (Expr.num 5) (Expr.num 1)) (Expr.num 4)).eval =
      (Expr.add (Expr.mul (Expr.num 5) (Expr.num 4)) (Expr.num 4)).eval :=
  eval_shift (Expr.num 5) (Expr.num 4)

-- @lesson 07-05
#guard (Expr.add (Expr.mul (Expr.num 5) (Expr.num 4)) (Expr.num 4)).eval == 24

/-- Two rules in a row on one expression: A2 multiplies out, then A1 swaps the first product.
The chain is `Eq.trans` (07-02) of two rule instances, plus one computation step (`rfl`). -/
-- @lesson 07-02
theorem distrib_then_swap :
    (Expr.mul (Expr.num 3) (Expr.add (Expr.num 4) (Expr.num 5))).eval =
      (Expr.add (Expr.mul (Expr.num 4) (Expr.num 3)) (Expr.mul (Expr.num 3) (Expr.num 5))).eval :=
  Eq.trans (eval_distrib (Expr.num 3) (Expr.num 4) (Expr.num 5))
    (congrArg (· + (Expr.mul (Expr.num 3) (Expr.num 5)).eval)
      (eval_mul_comm (Expr.num 3) (Expr.num 4)))

end OptimiserRules.Hidden
