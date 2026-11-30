-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BareIntro
Lesson 04-03, the share service. The goal is an implication, and the first line is `intro` with no
name after it. What name does the assumed condition get in the context, and can a later step still
use it?
-/
namespace BareIntro

theorem view_of_invite (invited member canView : Prop) (inviteRule : invited → member)
    (viewRule : member → canView) : invited → canView := by
  intro -- @at b1 -- @safe
  apply viewRule -- @at b2 -- @choice
  apply inviteRule -- @at b3 -- @choice
  assumption -- @at b4 -- @safe

end BareIntro
