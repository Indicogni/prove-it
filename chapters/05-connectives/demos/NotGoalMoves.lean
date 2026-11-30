-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotGoalMoves
The share policy says editors can edit (`editRule`), and this user cannot edit (`hNoEdit`). The
goal is `¬editor`: show that the user is not an editor. Each theorem below tries a different first
move on that same goal. Before you step through one, predict: does the move keep the goal
provable, fail with an error, or leave a goal that nothing can prove?
-/
namespace NotGoalMoves

theorem try_intro (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  intro hEditor -- @at t1 -- @safe
  exact hNoEdit (editRule hEditor) -- @at t1b -- @safe

theorem try_exfalso (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  exfalso -- @at t2 -- @choice
  sorry

theorem try_exact (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  exact hNoEdit

theorem try_contradiction (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  contradiction

theorem try_apply (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  apply hNoEdit

end NotGoalMoves
