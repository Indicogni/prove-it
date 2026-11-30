-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CommentRule
Lesson 04-03, the share service. The view rule says a member of the workspace can view the
document; the comment rule says a user who can view it and is verified may comment. In
`may_comment` the two facts about the user are in the context; in `comment_of_member` they are the
conditions of the statement itself. The goal is `canComment`, and no hypothesis says it. Which
move starts from the goal, and what does each step leave to prove? `may_comment_term` writes the
same proof as one term, inside out; `may_publish` applies a rule with three conditions.
-/
namespace CommentRule

theorem may_comment (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) : canComment := by
  apply commentRule -- @at c1 -- @choice
  · apply viewRule -- @at c2 -- @choice
    exact hMember -- @at c3 -- @safe
  · exact hVerified -- @at c4 -- @safe

theorem comment_of_member (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment) :
    member → verified → canComment := by
  intro hMember -- @at i1 -- @safe
  intro hVerified -- @at i2 -- @safe
  apply commentRule -- @at i3 -- @choice
  · apply viewRule -- @at i4 -- @choice
    assumption -- @at i5 -- @safe
  · assumption -- @at i6 -- @safe

theorem may_comment_term (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) : canComment := by
  exact commentRule (viewRule hMember) hVerified -- @at t1 -- @safe

-- @gate-leak-ok reason=no gate statement has this shape (DECISIONS/open-04-04-gate-leak-false-match.md)
theorem may_publish (canView verified signedIn canPublish : Prop)
    (publishRule : canView → verified → signedIn → canPublish)
    (hView : canView) (hVerified : verified) (hSigned : signedIn) : canPublish := by
  apply publishRule -- @at p1 -- @choice
  · exact hView -- @at p2 -- @safe
  · exact hVerified -- @at p3 -- @safe
  · exact hSigned -- @at p4 -- @safe

end CommentRule
