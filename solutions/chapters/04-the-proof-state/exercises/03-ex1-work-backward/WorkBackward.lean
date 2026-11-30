-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WorkBackward
Warm-up 04-03-ex1. The share service: an invited user is a member of the workspace
(`inviteRule`), a member can view the document (`viewRule`), and a user who can view it and is
verified may comment (`commentRule`). The worked proof `view_of_invite` proves an implication by
working backward from its goal; the faded proof `comment_of_view` is yours. The atoms are bare
propositions, not facts about a real request.
-/
namespace WorkBackward

/-- Worked proof: an invited user can view the document. Read it line by line in the editor
before the next theorem. -/
theorem view_of_invite (invited member canView : Prop)
    (inviteRule : invited → member) (viewRule : member → canView) : invited → canView := by
  intro hInvited
  apply viewRule
  apply inviteRule
  exact hInvited

/-- A verified user who can view the document may comment. -/
theorem comment_of_view (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) (hVerified : verified) :
    canView → canComment := by
  -- >>> GAP g1 (warm-up): assume the condition, then work backward from canComment.
  intro hView
  apply commentRule
  · exact hView
  · exact hVerified
  -- <<< GAP g1

/-- Witness for `view_of_invite`: the theorem itself at `invited := True`, `member := True`,
`canView := True`; one `decide` per hypothesis, in order. -/
theorem view_of_invite_witness : True → True :=
  view_of_invite True True True (by decide) (by decide)

/-- Witness for `comment_of_view`: the theorem itself at `canView := True`, `verified := True`,
`canComment := True`; one `decide` per hypothesis, in order. -/
theorem comment_of_view_witness : True → True :=
  comment_of_view True True True (by decide) (by decide)

end WorkBackward
