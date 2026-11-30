-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WriteTheTerm
Warm-up 04-05-ex1, on the share service. A worked pair comes first: the view rule used in a tactic
script, and the term that script builds, written out by hand. Then a script proving that an invited
user may comment, which chains three rules. Its term is yours to write, with no `by` at all.
-/
namespace WriteTheTerm

/-- Worked proof, as a script: work backward from `canView` with the view rule. The worked proofs
of this file are `example`s, proofs without a name. -/
example (member canView : Prop) (viewRule : member → canView) (hMember : member) :
    canView := by
  apply viewRule
  exact hMember

/-- The same statement as a term: the term that script builds. The rule is a function, so it is
applied to the proof it waits for. -/
example (member canView : Prop) (viewRule : member → canView)
    (hMember : member) : canView :=
  viewRule hMember

/-- A script for the comment rule, for a user who was invited to the workspace. `apply commentRule`
leaves one goal per condition of the rule; each bullet closes one. -/
example (invited member canView verified canComment : Prop)
    (inviteRule : invited → member) (viewRule : member → canView)
    (commentRule : canView → verified → canComment)
    (hInvited : invited) (hVerified : verified) : canComment := by
  apply commentRule
  · apply viewRule
    apply inviteRule
    exact hInvited
  · exact hVerified

/-- The same statement as the script above, proved by a term. -/
theorem may_comment (invited member canView verified canComment : Prop)
    (inviteRule : invited → member) (viewRule : member → canView)
    (commentRule : canView → verified → canComment)
    (hInvited : invited) (hVerified : verified) : canComment :=
  -- >>> GAP g1 (warm-up): write the term the script above builds, with no by.
  commentRule (viewRule (inviteRule hInvited)) hVerified
  -- <<< GAP g1

/-- Witness: `may_comment` itself with every proposition `True`; one `decide` per hypothesis, in
order. -/
theorem may_comment_witness : True :=
  may_comment True True True True True (by decide) (by decide) (by decide) (by decide)
    (by decide)

end WriteTheTerm
