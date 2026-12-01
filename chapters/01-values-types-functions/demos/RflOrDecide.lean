-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RflOrDecide
Lesson 01-05: a test that is not an equation. `sumTo n` adds the numbers from 0 to n. Is
`3 < sumTo 3` something `rfl` can prove? Something `decide` can?
-/
namespace RflOrDecide

/-- `sumTo n` is 0 + 1 + … + n. Chapter 02 teaches this way of writing a definition: one line
for 0, and one line for each number after it, which uses the line before. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

example : 3 < sumTo 3 := by decide

/--
error: Tactic `rfl` failed: The left-hand side
  3
is not definitionally equal to the right-hand side
  sumTo 3

⊢ 3 < sumTo 3
-/
#guard_msgs in
example : 3 < sumTo 3 := by rfl

end RflOrDecide
