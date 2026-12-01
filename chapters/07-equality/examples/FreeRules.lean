-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FreeRules
Lesson 07-01's worked file. Two facts that cost nothing but computation: the optimiser rule
`e + 0 ⇒ e` on chapter 02's expression tree, and `d ∣ 0` for every `d`. In each proof, what does
Lean compute, and what is left for the last step? The file says nothing about the rule
`0 + e ⇒ e`, which does not compute.
-/
namespace FreeRules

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

/-- The optimiser rule `e + 0 ⇒ e` is sound: the sum with `0` on the right means what `e` means. -/
theorem eval_add_zero (e : Expr) : (Expr.add e (Expr.num 0)).eval = e.eval := by
  change e.eval + 0 = e.eval -- @at f1 -- @safe
  rfl -- @at f2 -- @safe

/-- Every number divides `0`. -/
theorem dvd_zero_free (d : Nat) : d ∣ 0 := by
  exists 0 -- @at f3 -- @choice

end FreeRules
