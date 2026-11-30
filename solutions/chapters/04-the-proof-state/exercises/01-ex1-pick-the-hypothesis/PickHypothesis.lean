-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PickHypothesis
Warm-up 04-01-ex1. The share service: three facts about one user, `signedIn` (signed in),
`verified` (email address verified) and `member` (a member of the document's workspace). Each goal
asks for one of the three. The worked proof `signed_user` shows the move; the two theorems after it
are yours. The atoms are bare propositions, not facts about a real request.
-/
namespace PickHypothesis

/-- Worked proof: the goal is `signedIn`, and `hSigned` is a proof of `signedIn`. Read it before
the next two theorems. It is an `example`, a proof without a name. -/
example (signedIn verified member : Prop)
    (hSigned : signedIn) (hVerified : verified) (hMember : member) : signedIn := by
  exact hSigned

/-- Same three facts; the goal is `member`. -/
theorem member_user (signedIn verified member : Prop)
    (hSigned : signedIn) (hVerified : verified) (hMember : member) : member := by
  -- >>> GAP g1 (warm-up): hand over the hypothesis whose type is the goal.
  exact hMember
  -- <<< GAP g1

/-- Same three facts; the goal is `verified`. -/
theorem verified_user_again (signedIn verified member : Prop)
    (hSigned : signedIn) (hVerified : verified) (hMember : member) : verified := by
  -- >>> GAP g2 (warm-up): hand over the hypothesis whose type is the goal.
  exact hVerified
  -- <<< GAP g2

/-- Witness for `member_user`: the theorem itself at `signedIn := True`, `verified := True`,
`member := True`; one `decide` per hypothesis, in order. -/
theorem member_user_witness : True :=
  member_user True True True (by decide) (by decide) (by decide)

/-- Witness for `verified_user_again`: the theorem itself at the same values. -/
theorem verified_user_again_witness : True :=
  verified_user_again True True True (by decide) (by decide) (by decide)

end PickHypothesis
