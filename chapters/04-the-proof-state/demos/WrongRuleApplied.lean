-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongRuleApplied
Lesson 04-06, the share service. Two rules let a user view a document: workspace members may view,
and so may anyone signed in through a share link. Invited users become members. This user is
signed in through a share link. Lean underlines the last line. Which line holds the mistake?
-/
namespace WrongRuleApplied

theorem may_view (invited member linkUser canView : Prop)
    (inviteRule : invited → member) (memberRule : member → canView)
    (linkRule : linkUser → canView) (hLink : linkUser) : canView := by
  apply memberRule -- @at r1 -- @choice
  apply inviteRule -- @at r2 -- @choice
  exact hLink -- @at r3 -- @safe

end WrongRuleApplied
