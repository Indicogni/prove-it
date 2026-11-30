-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShareForward
Core 04-04-ex2 (code variant). The share service: may this user share the document? In
`may_share` the named facts are laid out for you, and you write the proof of each one. In
`may_export` a new rule, `exportRule`, needs `canView` a second time; you write the named facts
yourself. In `may_comment_first` the last step comes first, with `suffices`. The atoms are bare propositions, not facts about a real request.
-/
namespace ShareForward

/-- A member who is verified and signed in may share: view first, then comment, then share. -/
theorem may_share (member signedIn verified canView canComment canShare : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (shareRule : canComment → signedIn → canShare)
    (hMember : member) (hVerified : verified) (hSigned : signedIn) : canShare := by
  have hView : canView :=
    -- >>> GAP g1 (core): a proof of canView from the hypotheses.
    viewRule hMember
    -- <<< GAP g1
  have hComment : canComment :=
    -- >>> GAP g2 (core): a proof of canComment; hView is in the context now.
    commentRule hView hVerified
    -- <<< GAP g2
  -- >>> GAP g3 (core): finish with the share rule.
  exact shareRule hComment hSigned
  -- <<< GAP g3

/-- `exportRule` says a user who may view and may comment may export the document (`canExport`).
`canView` is needed twice: once for commenting, once for exporting. -/
theorem may_export (member verified canView canComment canExport : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (exportRule : canView → canComment → canExport)
    (hMember : member) (hVerified : verified) : canExport := by
  -- >>> GAP g4 (core): name hView : canView first, then hComment : canComment, then finish.
  have hView : canView := viewRule hMember
  have hComment : canComment := commentRule hView hVerified
  exact exportRule hView hComment
  -- <<< GAP g4

/-- A member who is verified may comment, with the last step stated first: it suffices to show
that the user may view. -/
theorem may_comment_first (member verified canView canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) : canComment := by
  suffices hView : canView by
    -- >>> GAP g5 (core): prove canComment, using hView and the comment rule.
    exact commentRule hView hVerified
    -- <<< GAP g5
  -- >>> GAP g6 (core): write the checkpoint show canView, then prove it.
  show canView
  exact viewRule hMember
  -- <<< GAP g6

/-- Witness for `may_share`: the theorem itself with every atom `True`; one `decide` per
hypothesis, in order. -/
theorem may_share_witness : True :=
  may_share True True True True True True (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide)

/-- Witness for `may_export`: the theorem itself with every atom `True`; one `decide` per
hypothesis, in order. -/
theorem may_export_witness : True :=
  may_export True True True True True (by decide) (by decide) (by decide) (by decide) (by decide)

/-- Witness for `may_comment_first`: the theorem itself with every atom `True`; one `decide` per
hypothesis, in order. -/
theorem may_comment_first_witness : True :=
  may_comment_first True True True True (by decide) (by decide) (by decide) (by decide)

end ShareForward
