-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideBudget
Lesson 42-01: one claim about triangular numbers, proved two ways under the same small heartbeat
budget. `decide` checks the eighty cases one by one; the other proof uses a lemma that covers
every `n` at once. Which one fits in the budget?
-/
namespace DecideBudget

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/-- Every triangular number is at most the square. -/
theorem tri_le (n : Nat) : tri n ≤ n * n := by
  have h := two_mul_tri n
  have h2 := Nat.le_mul_self n
  simp only [Nat.mul_add, Nat.mul_one] at h
  omega

/--
error: (deterministic) timeout at `whnf`, maximum number of heartbeats (100) has been reached

Note: Use `set_option maxHeartbeats <num>` to set the limit.

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
set_option maxHeartbeats 100 in
example : ∀ n < 80, tri n ≤ n * n := by
  decide

set_option maxHeartbeats 100 in
/-- The same claim under the same budget, from the lemma. -/
theorem tri_le_below_80 : ∀ n < 80, tri n ≤ n * n := by
  intro n _
  exact tri_le n

-- A closed claim far out, by computation, under Lean's default heartbeat budget.
/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : tri 1000 = 500500 := by
  decide

end DecideBudget
