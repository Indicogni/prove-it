-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwapBeforeSpread
A product of a value with a sum, `a.eval * (b.eval + c.eval)`, set equal to the two products
spread out, and one rewrite that is true but does not spread anything: `rw [Nat.mul_comm]`.
Which product does it turn round, and what is the goal afterwards? The proof stops there with
`sorry`; this file proves nothing about the optimiser.
-/
namespace SwapBeforeSpread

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

theorem swap_first (a b c : Expr) :
    (Expr.mul a (Expr.add b c)).eval = (Expr.add (Expr.mul a b) (Expr.mul a c)).eval := by
  show a.eval * (b.eval + c.eval) = a.eval * b.eval + a.eval * c.eval -- @at p0
  rw [Nat.mul_comm] -- @at p1
  sorry

end SwapBeforeSpread
