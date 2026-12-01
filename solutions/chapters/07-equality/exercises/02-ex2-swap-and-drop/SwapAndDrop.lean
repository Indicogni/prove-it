-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwapAndDrop
Core item for lesson 07-02, code lens: two rules of the optimiser, the peephole simplifier on
chapter 02's expression tree. A rule is sound when both sides evaluate to the same number for
every subexpression. Each proof starts by restating the goal with the arithmetic in plain sight
(`show`, supplied); the rewriting is yours. Nothing here is about overflow: `Nat` has none.
-/
namespace SwapAndDrop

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

/-- The rule `e * 1 ⇒ e` drops a multiplication by one. -/
theorem eval_mul_one (e : Expr) : (Expr.mul e (Expr.num 1)).eval = e.eval := by
  show e.eval * 1 = e.eval
  -- >>> GAP g1 (core): one library rule whose left side is in the goal.
  rw [Nat.mul_one]
  -- <<< GAP g1

/-- The rule `a + (b + c) ⇒ b + (a + c)` moves `b` to the front, so that a constant `b` can meet
another constant later. -/
theorem eval_add_left_comm (a b c : Expr) :
    (Expr.add a (Expr.add b c)).eval = (Expr.add b (Expr.add a c)).eval := by
  show a.eval + (b.eval + c.eval) = b.eval + (a.eval + c.eval)
  -- >>> GAP g2 (core): regroup the left side, swap its first two operands, regroup back.
  rw [← Nat.add_assoc, Nat.add_comm a.eval b.eval, Nat.add_assoc]
  -- <<< GAP g2

end SwapAndDrop
