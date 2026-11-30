-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExactNotApply
Lesson 04-03, the share service. The comment rule says a user who can view the document and is
verified may comment. Both conditions are in the context, and the goal is the rule's conclusion.
What does `exact commentRule` do?
-/
namespace ExactNotApply

theorem may_comment (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) (hView : canView) (hVerified : verified) :
    canComment := by
  exact commentRule

end ExactNotApply
