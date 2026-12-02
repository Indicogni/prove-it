-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# AtAPoint
Lesson 32-03: two small facts the diagonal argument leans on. An equation between two functions
says something at every input: how do you get the equation at one input out of it? And a Boolean
is never equal to its own negation: how many cases does that take? Both are about tests on `ℕ`;
nothing here is about sets.
-/
namespace AtAPoint

/-- Two tests that are equal as functions give the same answer at 3. If `p 3 = true`, what is
`q 3`? -/
theorem agree_at_three (p q : ℕ → Bool) (h : p = q) (hp : p 3 = true) : q 3 = true := by
  have h3 : p 3 = q 3 := congrArg (fun g => g 3) h -- @at c1
  rw [← h3] -- @at c2
  exact hp -- @at c3

/-- A Boolean is never its own negation. How many cases are there? -/
theorem not_ne_self (b : Bool) : (!b) ≠ b := by
  cases b <;> decide -- @at c4

end AtAPoint
