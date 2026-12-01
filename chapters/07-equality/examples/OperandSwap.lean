-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OperandSwap
An optimiser rule on chapter 02's expression tree: swap the two operands of a sum. The rule is
sound when both sides evaluate to the same number for every pair of subexpressions. The proof
restates the goal with the sums in plain sight, then rewrites. Nothing here is about overflow:
`Nat` has none.
-/
namespace OperandSwap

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

/-- The rule `a + b ⇒ b + a` keeps the value of every sum. -/
theorem eval_add_comm (a b : Expr) : (Expr.add a b).eval = (Expr.add b a).eval := by
  show a.eval + b.eval = b.eval + a.eval -- @at o1 -- @safe
  rw [Nat.add_comm] -- @at o2 -- @safe

end OperandSwap
