-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FixTheNames
Warm-up 04-06-ex1, the share service. A worked proof (`may_comment`) repairs the swapped names of
`demos/SwappedNames.lean`; then you prove the share rule's version, `may_share`, whose statement
lists the two conditions in the other order from the rule. A teammate's failing attempt at the
same statement is `demos/SwappedNamesShare.lean`.
-/
namespace FixTheNames

/-- Worked proof: the comment rule, with the conditions named in the order the statement lists
them (`canView` first, then `verified`). Read it before the next theorem. -/
theorem may_comment (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) :
    canView → verified → canComment := by
  intro hView
  intro hVerified
  apply commentRule
  · exact hView
  · exact hVerified

/-- The share rule asks for `canComment` first, then `signedIn`; the statement lists `signedIn`
first. -/
theorem may_share (signedIn canComment canShare : Prop)
    (shareRule : canComment → signedIn → canShare) :
    signedIn → canComment → canShare := by
  -- >>> GAP g1 (warm-up): name both conditions after their types, then use the rule.
  intro hSigned
  intro hComment
  apply shareRule
  · exact hComment
  · exact hSigned
  -- <<< GAP g1

/-- Witness for `may_comment`: the theorem at `canView := True`, `verified := True`,
`canComment := True`; one `decide` for the rule, then one for each condition. -/
theorem may_comment_witness : True :=
  may_comment True True True (by decide) (by decide) (by decide)

/-- Witness for `may_share`: the theorem at `signedIn := True`, `canComment := True`,
`canShare := True`; one `decide` for the rule, then one for each condition. -/
theorem may_share_witness : True :=
  may_share True True True (by decide) (by decide) (by decide)

end FixTheNames
