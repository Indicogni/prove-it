-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwSeesSyntax
`rw [Nat.zero_add]` looks for the pattern `0 + ?n` in the goal. In each refusal below, the
equation is true and the goal is provable. Why does `rw` not find a place to use it? After each
refusal, a version that works.
-/
namespace RwSeesSyntax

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

/-! ## The `+` is inside `eval`, not in the goal -/

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  ((Expr.num 0).add e).eval = e.eval

e : Expr
⊢ ((Expr.num 0).add e).eval = e.eval
-/
#guard_msgs in
example (e : Expr) : (Expr.add (Expr.num 0) e).eval = e.eval := by
  rw [Nat.zero_add]

example (e : Expr) : (Expr.add (Expr.num 0) e).eval = e.eval := by
  change 0 + e.eval = e.eval
  rw [Nat.zero_add]

/-! ## `1 * d` and `d * 1` are different shapes -/

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  1 * ?n
in the target expression
  d = d * 1

d : Nat
⊢ d = d * 1
-/
#guard_msgs in
example (d : Nat) : d ∣ d := by
  exists 1
  rw [Nat.one_mul]

example (d : Nat) : d ∣ d := by
  exists 1
  rw [Nat.mul_one]

end RwSeesSyntax
