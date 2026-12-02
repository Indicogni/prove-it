-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OptimiserRules
Gate 07: five rewrite rules of a peephole optimiser for chapter 02's expression tree, each with
the claim that it keeps the value of every expression. A rule `lhs ⇒ rhs` is sound when
`lhs.eval = rhs.eval` for every choice of subexpressions. Part A needs rewriting with library
equations; part B may finish with `omega`. The file says nothing about the optimiser's code,
the order it applies the rules in, or whether it terminates.
-/
namespace OptimiserRules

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

/-! ## Part A: rewrite chains -/

/-- Operands of a product can be swapped. -/
axiom mul_swap (x y : Nat) : x * y = y * x

/-- Rule A1, `a * b ⇒ b * a`: swapping the operands of a product keeps its value. -/
theorem eval_mul_comm (a b : Expr) : (Expr.mul a b).eval = (Expr.mul b a).eval := by
  show a.eval * b.eval = b.eval * a.eval
  -- >>> GAP g1 (core): turn the left product round with one library equation.
  rw [mul_swap]
  -- <<< GAP g1

/-- Rule A2, `a * (b + c) ⇒ a * b + a * c`: multiplying out keeps the value. -/
theorem eval_distrib (a b c : Expr) :
    (Expr.mul a (Expr.add b c)).eval = (Expr.add (Expr.mul a b) (Expr.mul a c)).eval := by
  show a.eval * (b.eval + c.eval) = a.eval * b.eval + a.eval * c.eval
  -- >>> GAP g2 (core): multiply out the left side with one library equation.
  rw [Nat.mul_add]
  -- <<< GAP g2

/-- Rule A3, `a * c + (b * c + d) ⇒ (a + b) * c + d`: in a sum, two neighbouring terms with a common
right factor are merged by factoring it out, and that keeps the value. -/
theorem eval_factor (a b c d : Expr) :
    (Expr.add (Expr.mul a c) (Expr.add (Expr.mul b c) d)).eval =
      (Expr.add (Expr.mul (Expr.add a b) c) d).eval := by
  show a.eval * c.eval + (b.eval * c.eval + d.eval) = (a.eval + b.eval) * c.eval + d.eval
  -- >>> GAP g3 (core): one rewrite list: bring the two products together, then factor out `c.eval`.
  rw [← Nat.add_assoc, ← Nat.add_mul]
  -- <<< GAP g3

/-! ## Part B: calculations where `omega` may finish -/

/-- Rule B1, `e + e ⇒ 2 * e`: a sum of two equal parts is twice the part. -/
theorem eval_double (e : Expr) : (Expr.add e e).eval = (Expr.mul (Expr.num 2) e).eval := by
  show e.eval + e.eval = 2 * e.eval
  -- >>> GAP g4 (core): close the arithmetic goal.
  omega
  -- <<< GAP g4

/-- Rule B2, `(a + 1) * b ⇒ a * b + b`: one more copy of `b`. -/
theorem eval_shift (a b : Expr) :
    (Expr.mul (Expr.add a (Expr.num 1)) b).eval = (Expr.add (Expr.mul a b) b).eval := by
  show (a.eval + 1) * b.eval = a.eval * b.eval + b.eval
  calc (a.eval + 1) * b.eval = a.eval * b.eval + 1 * b.eval := by
        -- >>> GAP g5 (core): the reason for this link: multiply out the product of a sum.
        rw [Nat.add_mul]
        -- <<< GAP g5
    _ = a.eval * b.eval + b.eval := by
        -- >>> GAP g6 (core): the reason for this link: what is left is linear.
        omega
        -- <<< GAP g6

end OptimiserRules
