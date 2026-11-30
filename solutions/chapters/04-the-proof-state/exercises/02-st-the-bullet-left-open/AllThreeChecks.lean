-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AllThreeChecks
Read-the-state item 04-02-st. A teammate proved that a user who is signed in, verified and a member
of the workspace passes all three checks, and Lean rejected the proof. Their attempt is
`demos/BulletLeftOpen.lean`. Here you prove the same statement. The atoms are bare propositions;
nothing here is about the code of a real access check.
-/
namespace AllThreeChecks

theorem all_three_checks (signedIn verified member : Prop) (hSigned : signedIn)
    (hVerified : verified) (hMember : member) : signedIn ∧ verified ∧ member := by
  constructor
  · exact hSigned
  · -- the second goal: verified ∧ member
    constructor
    · -- the first goal of this split
      -- >>> GAP g1 (read-state): close this goal.
      exact hVerified
      -- <<< GAP g1
    · -- the second goal of this split
      -- >>> GAP g2 (read-state): close this goal.
      exact hMember
      -- <<< GAP g2

/-- Witness: `all_three_checks` itself with every atom set to `True`; one `decide` per
hypothesis, in order. -/
theorem all_three_checks_witness : True ∧ True ∧ True :=
  all_three_checks True True True (by decide) (by decide) (by decide)

end AllThreeChecks
