-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IntroTwoNames
Lesson 04-03, the share service. The goal `member → verified → canComment` has two conditions.
One `intro` line with two names assumes both. Which name goes to which condition?
-/
namespace IntroTwoNames

theorem comment_of_member (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment) :
    member → verified → canComment := by
  intro hMember hVerified -- @at t1 -- @safe
  apply commentRule
  · apply viewRule
    exact hMember
  · exact hVerified

end IntroTwoNames
