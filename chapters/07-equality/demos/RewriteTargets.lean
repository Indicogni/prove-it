-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteTargets
One goal, `a + b + c = c + (b + a)`, and a choice of rewrites. Each rewrite rule is a true
equation; which `+` in the goal does each one change, and does any of them close the goal?
Lesson 07-02's Tactic Predictor (rewrite mode) runs every candidate at anchor `r1`. The goal
shows no brackets on its left side: does it contain the sum `b + c`?

The last theorem asks the same question about the order of the search: its left side is a
product with a sum inside it, and its right side is a sum. Which sum does `rw [Nat.add_comm]`
swap first?
-/
namespace RewriteTargets

theorem shuffle (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm a b] -- @at r1 -- @safe
  rw [Nat.add_comm (b + a) c] -- @at r2 -- @safe

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  b + c
in the target expression
  a + b + c = c + (b + a)

a b c : Nat
⊢ a + b + c = c + (b + a)
-/
#guard_msgs in
example (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm b c]

/-! ## The search order: a sum inside the left side, or the sum that is the right side? -/

theorem left_side_first (a b c : Nat) : a * (b + c) = a * c + a * b := by
  rw [Nat.add_comm] -- @at s1 -- @safe
  rw [Nat.mul_add] -- @at s2 -- @safe

end RewriteTargets
