-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MixedModes
Core 04-05-ex2 (code variant), on the share service. Two proofs that switch between term mode and
tactic mode. In the first, a term holds a tactic block: the pair's second half is yours, as
tactics. In the second, a script holds a term: after `exact show canComment from`, what follows is
a term, and it is yours.
-/
namespace MixedModes

/-- The user may view and may comment. The first half of the pair is supplied as a term. -/
theorem view_and_comment (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) : canView ∧ canComment :=
  ⟨viewRule hMember, by
    -- >>> GAP g1 (core): prove canComment with tactics.
    apply commentRule
    · exact viewRule hMember
    · exact hVerified
    -- <<< GAP g1
  ⟩

/-- An invited user may share. The script applies the share rule; the first bullet switches to a
term. -/
theorem may_share (invited member canView verified canComment signedIn canShare : Prop)
    (inviteRule : invited → member) (viewRule : member → canView)
    (commentRule : canView → verified → canComment) (shareRule : canComment → signedIn → canShare)
    (hInvited : invited) (hVerified : verified) (hSigned : signedIn) : canShare := by
  apply shareRule
  · exact show canComment from
      -- >>> GAP g2 (core): one term of type canComment, with no by.
      commentRule (viewRule (inviteRule hInvited)) hVerified
      -- <<< GAP g2
  · exact hSigned

/-- Witness: `view_and_comment` itself with every proposition `True`; one `decide` per
hypothesis. -/
theorem view_and_comment_witness : True ∧ True :=
  view_and_comment True True True True (by decide) (by decide) (by decide) (by decide)

/-- Witness: `may_share` itself with every proposition `True`; one `decide` per hypothesis. -/
theorem may_share_witness : True :=
  may_share True True True True True True True (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide)

end MixedModes
