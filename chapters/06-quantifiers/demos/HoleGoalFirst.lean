-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HoleGoalFirst
After `refine ⟨?_, ?_⟩` there are two goals. This proof writes the lemma for `3 < ?n` on the next
line, with no `case`. Which goal does that line act on, and what does Lean say?
-/
namespace HoleGoalFirst

theorem above_three : ∃ n : Nat, 3 < n := by
  refine ⟨?_, ?_⟩ -- @at s1 -- @safe
  exact Nat.lt_add_one 3 -- @at s2

end HoleGoalFirst
