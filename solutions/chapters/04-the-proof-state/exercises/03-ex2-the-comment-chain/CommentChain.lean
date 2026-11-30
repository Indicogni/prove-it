-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CommentChain
Core 04-03-ex2 (code variant). The share service: an invited user is a member of the workspace
(`inviteRule`), a member can view the document (`viewRule`), and a user who can view it and is
verified may comment (`commentRule`). Prove that an invited, verified user may comment. The
atoms are bare propositions, not facts about a real request.
-/
namespace CommentChain

theorem comment_of_invite (invited member canView verified canComment : Prop)
    (inviteRule : invited → member) (viewRule : member → canView)
    (commentRule : canView → verified → canComment) :
    invited → verified → canComment := by
  intro hInvited
  -- >>> GAP g1 (core): assume the second condition, then work backward from canComment.
  intro hVerified
  apply commentRule
  · apply viewRule
    apply inviteRule
    exact hInvited
  · exact hVerified
  -- <<< GAP g1

/-- Witness for `comment_of_invite`: the theorem itself at every atom `:= True`; one `decide` per
hypothesis (`inviteRule`, `viewRule`, `commentRule`), in order. -/
theorem comment_of_invite_witness : True → True → True :=
  comment_of_invite True True True True True (by decide) (by decide) (by decide)

end CommentChain
