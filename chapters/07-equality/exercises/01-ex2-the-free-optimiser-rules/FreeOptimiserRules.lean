-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FreeOptimiserRules
Core exercise (code lens) 07-01-ex2. Three rewrite rules of a peephole optimiser on chapter 02's
expression tree, each shown sound: the expression before the rule and the expression after it
evaluate to the same number. Two rules hold by computation alone. The third does not compute,
so it needs a fact, which this file hands in as a hypothesis; lesson 07-02 shows where the library
keeps that fact.
-/
namespace FreeOptimiserRules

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

/-- The rule `e * 0 ⇒ 0`: a product with the number `0` on the right evaluates to `0`. -/
-- >>> GAP g1 (core): the left side computes to `0`; ask Lean to check that.
theorem eval_mul_zero (e : Expr) : (Expr.mul e (Expr.num 0)).eval = 0 := by
  sorry -- GAP
-- <<< GAP g1

/-- Constant folding: `num a + num b ⇒ num (a + b)`, computing the sum before the program runs. -/
-- >>> GAP g2 (core): both sides compute to the same sum; ask Lean to check that.
theorem eval_fold_add (a b : Nat) :
    (Expr.add (Expr.num a) (Expr.num b)).eval = (Expr.num (a + b)).eval := by
  sorry -- GAP
-- <<< GAP g2

/-- The rule `0 + e ⇒ e`, with the fact it needs handed in as `hz`. The `change` line is supplied:
it restates the goal as what the left side computes to, and Lean checks that. -/
theorem eval_zero_add_of (hz : ∀ n : Nat, 0 + n = n) (e : Expr) :
    (Expr.add (Expr.num 0) e).eval = e.eval := by
  change 0 + e.eval = e.eval
  -- >>> GAP g3 (core): the goal is one instance of `hz`; use it.
  sorry -- GAP
  -- <<< GAP g3

/-- Witness: `eval_zero_add_of` applied to the library's proof of its hypothesis (lesson 07-02
introduces `Nat.zero_add`) and to the expression `num 5`. -/
theorem eval_zero_add_of_witness :
    (Expr.add (Expr.num 0) (Expr.num 5)).eval = (Expr.num 5).eval :=
  eval_zero_add_of Nat.zero_add (Expr.num 5)

end FreeOptimiserRules
