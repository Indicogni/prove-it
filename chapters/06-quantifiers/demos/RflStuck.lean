-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RflStuck
`rfl` proves an equation when both sides compute to the same term. Multiplication and addition on
`Nat` compute by recursion on their second argument. Which of these equations can `rfl` close, with
`a` and `n` unknown, and where does the computation stop?
-/
namespace RflStuck

/--
error: Tactic `rfl` failed: The left-hand side
  a
is not definitionally equal to the right-hand side
  a * 1

a : Nat
⊢ a = a * 1
-/
#guard_msgs in
example (a : Nat) : a = a * 1 := by rfl

/-- What `a * 1` computes to, with `a` unknown. -/
theorem times_one_unfolds (a : Nat) : a * 1 = 0 + a := by rfl

/-- Zero as the second argument of a multiplication. -/
theorem times_zero (n : Nat) : n * 0 = 0 := by rfl

/--
error: Tactic `rfl` failed: The left-hand side
  0 + n
is not definitionally equal to the right-hand side
  n

n : Nat
⊢ 0 + n = n
-/
#guard_msgs in
example (n : Nat) : 0 + n = n := by rfl

end RflStuck
