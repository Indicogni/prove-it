-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MulOneStuck
A teammate's proof that the optimiser rule `e * 1 ⇒ e` is sound, by `rfl`. The hypothesis `hz`
is there, but `rfl` does not use hypotheses. What does Lean say it compared?
-/
namespace MulOneStuck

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

theorem eval_mul_one_of (hz : ∀ n : Nat, 0 + n = n) (e : Expr) :
    (Expr.mul e (Expr.num 1)).eval = e.eval := by
  rfl

end MulOneStuck
