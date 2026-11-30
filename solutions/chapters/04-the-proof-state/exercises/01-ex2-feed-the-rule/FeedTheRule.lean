-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FeedTheRule
Core 04-01-ex2 (code variant). The share service's rules sit in the context as hypotheses whose
types are arrows: `viewRule : member → canView` (members may view), `linkRule : linkUser → canView`
(a user who arrived through a share link may view), `commentRule : canView → verified → canComment`
(a verified user who may view may comment). Read each rule's type, then decide what to feed it. The
atoms are bare propositions; nothing here is about the code of a real service.
-/
namespace FeedTheRule

/-- Two rules end in `canView`; the context holds one fact. Which rule can that fact feed? -/
theorem may_view_link (member linkUser canView : Prop)
    (viewRule : member → canView) (linkRule : linkUser → canView) (hLink : linkUser) :
    canView := by
  -- >>> GAP g1 (core): call the rule whose input the context can supply.
  exact linkRule hLink
  -- <<< GAP g1

/-- `commentRule` takes two inputs, a proof of `canView` and then a proof of `verified`. The
context has no proof of `canView` yet. -/
theorem may_comment (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) : canComment := by
  -- >>> GAP g2 (core): build a proof of canComment from the two rules and the two facts.
  exact commentRule (viewRule hMember) hVerified
  -- <<< GAP g2

/-- Witness for `may_view_link`: the theorem itself at `member := False`, `linkUser := True`,
`canView := True`; one `decide` per hypothesis, in order. -/
theorem may_view_link_witness : True :=
  may_view_link False True True (by decide) (by decide) (by decide)

/-- Witness for `may_comment`: the theorem itself with every atom `True`; one `decide` per
hypothesis, in order. -/
theorem may_comment_witness : True :=
  may_comment True True True True (by decide) (by decide) (by decide) (by decide)

end FeedTheRule
