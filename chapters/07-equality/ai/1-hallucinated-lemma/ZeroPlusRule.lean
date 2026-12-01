-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroPlusRule
AI item 07-ai1. An assistant's soundness proof for the optimiser rule `0 + e ⇒ e`, which does
not build. The statement and the `show` line are copied unchanged from `output/Proof.lean.txt`;
the assistant's last line is inside the GAP region, as it was run. The file leaves out the
optimiser's code and when it applies the rule.
-/
namespace ZeroPlusRule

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

/-- The rule `0 + e ⇒ e`: adding zero on the left keeps the value of every expression. -/
theorem eval_zero_add (e : Expr) : (Expr.add (Expr.num 0) e).eval = e.eval := by
  show 0 + e.eval = e.eval
  -- >>> GAP g1 (ai): the assistant's last line, as it was run. Repair it, then delete the GAP marker. -- @shipped
  exact Nat.add_zero e.eval -- GAP
  -- <<< GAP g1

end ZeroPlusRule
