-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LeftSideComputes
Read-the-state item 07-01-st. A teammate tried to prove the optimiser rule `e * 1 ⇒ e` sound with
`rfl`, and Lean refused (`demos/MulOneStuck.lean`). Work out what the left side computes to, write
it in `ANSWERS.toml`, then prove the rule with the fact the teammate already had in hand.
-/
namespace LeftSideComputes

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

/-- The rule `e * 1 ⇒ e`, with a fact about `0 + n` handed in as `hz`. -/
-- >>> GAP g1 (read-state): the goal is, up to computation, one instance of `hz`; use it.
theorem eval_mul_one_of (hz : ∀ n : Nat, 0 + n = n) (e : Expr) :
    (Expr.mul e (Expr.num 1)).eval = e.eval := by
  exact hz e.eval
-- <<< GAP g1

/-- Witness: `eval_mul_one_of` applied to the library's proof of its hypothesis (lesson 07-02
introduces `Nat.zero_add`) and to the expression `num 7`. -/
theorem eval_mul_one_of_witness : (Expr.mul (Expr.num 7) (Expr.num 1)).eval = (Expr.num 7).eval :=
  eval_mul_one_of Nat.zero_add (Expr.num 7)

end LeftSideComputes
