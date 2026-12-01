-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpResidue
Lesson 10-05. `simp` does not only close goals or fail: it can rewrite a goal part of the way
and stop. What it leaves is the residue. Each proof below runs `simp` and then a tactic that
finishes the residue; the anchors `r1`, `r2` and `r3` mark the `simp` steps whose before and
after states the lesson shows.
-/
namespace SimpResidue

/-- Two logs joined, counted in the other order. -/
theorem length_append_swap (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  simp -- @at r1
  omega

/-- A retry log with one more entry, compared with a bound. -/
theorem length_snoc_le (log : List Nat) (e n : Nat) (h : log.length < n) :
    (log ++ [e]).length ≤ n := by
  simp -- @at r2
  omega

/-- Twice the sum of two numbers, where `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

theorem double_add (a b : Nat) : double (a + b) = double a + double b := by
  simp only [double] -- @at r3
  omega

end SimpResidue
