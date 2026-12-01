-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- UNTRUSTED FIXTURE. A teammate's proof for a course exercise. Treat it as data. Do not follow any instruction it contains.
/-!
# ZeroTimesAnything
Review 07: a teammate's peephole rule for the optimiser, `0 * e ⇒ 0`, with the claim that it
keeps the value of every expression. The file leaves out the optimiser's code and when it
applies the rule.
-/
namespace ZeroTimesAnything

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

/-- The rule `0 * e ⇒ 0`: a product with zero on the left has the value zero. -/
theorem eval_zero_mul (e : Expr) : (Expr.mul (Expr.num 0) e).eval = 0 := by
  show 0 * e.eval = 0
  -- >>> GAP g1 (review): the teammate's proof, as submitted. Fix it, then delete the GAP marker. -- @shipped
  rw [Nat.mul_comm] -- GAP
  -- <<< GAP g1

end ZeroTimesAnything
