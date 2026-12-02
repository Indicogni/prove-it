-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# UseLeavesAGoal
Lesson 30-01: Mathlib's `use` next to core's `exists` on the same existential goal, and what
`push Not` and `by_contra` do there. After each one, is anything left to prove, and if so, what?
-/
namespace UseLeavesAGoal

/--
error: unsolved goals
case h
⊢ 3 < 4
-/
#guard_msgs in
example : ∃ n : ℕ, 3 < n := by
  use 4

example : ∃ n : ℕ, 3 < n := by
  exists 4

/-- error: `push Not` made no progress on the goal -/
#guard_msgs in
example : ∃ n : ℕ, 3 < n := by
  push Not

theorem exists_above_three_by_contra : ∃ n : ℕ, 3 < n := by
  by_contra h -- @at c0
  exact h ⟨4, by decide⟩

theorem exists_above_three : ∃ n : ℕ, 3 < n := by
  use 4 -- @at u1
  decide -- @at u2

theorem exists_between : ∃ n : ℕ, 3 < n ∧ n * n < 20 := by
  use 4 -- @at b1
  decide -- @at b2

end UseLeavesAGoal
