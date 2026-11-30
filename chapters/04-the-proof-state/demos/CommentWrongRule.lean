-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CommentWrongRule
Lesson 04-06, the share service. A user may view a document as a workspace member or through a
share link, and invited users become members. This user was invited by email and has a verified
address. A teammate's proof that the user may comment fails on its last line inside the first
bullet. Which line holds the mistake, and what should it have been?
-/
namespace CommentWrongRule

theorem may_comment (member invited linkUser verified canView canComment : Prop)
    (viewRule : member → canView) (linkRule : linkUser → canView) (inviteRule : invited → member)
    (commentRule : canView → verified → canComment) (hInvited : invited) (hVerified : verified) :
    canComment := by
  apply commentRule -- @at c1 -- @choice
  · apply linkRule -- @at c2 -- @choice
    exact hInvited -- @at c3 -- @safe
  · exact hVerified -- @at c4 -- @safe

end CommentWrongRule
