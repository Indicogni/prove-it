-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProofEndsEarly
Lesson 04-06. The proof stops one step short: a goal is still open after the last line. Where
does Lean put the error, and what does the message print?
-/
namespace ProofEndsEarly

theorem may_comment (member canView verified canComment : Prop) (viewRule : member → canView)
    (commentRule : canView → verified → canComment) (hMember : member) (hVerified : verified) :
    canComment := by
  apply commentRule
  · apply viewRule
    exact hMember

end ProofEndsEarly
