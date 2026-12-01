-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumTo
Lesson 10-05. Chapter 08's sum `0 + 1 + ⋯ + n` and its closed form, proved by induction. The
step multiplies out both the induction hypothesis and the goal, then hands the result to a
decider. What does the `simp only` line leave, in `ih` and in the goal, and why does the next
line need both? It starts with commit a's goal: what does `simp` leave there? The file says
nothing about any other way of computing a sum.
-/
namespace SumTo

/-- Commit a's goal: two logs joined, counted in the other order. What does `simp` leave? -/
theorem length_append_swap (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  simp -- @at a1
  omega -- @at a2

/-- `sumTo n` is `0 + 1 + ⋯ + n`. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- Twice the sum of the first `n` numbers is `n * (n + 1)`. -/
theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl -- @at z1
  | succ k ih =>
    simp only [sumTo, Nat.mul_add, Nat.add_mul] at ih ⊢ -- @at s1
    omega -- @at s2

end SumTo
