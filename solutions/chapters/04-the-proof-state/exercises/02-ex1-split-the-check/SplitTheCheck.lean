-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitTheCheck
Warm-up 04-02-ex1. The share service checks two facts about a user at once. A worked proof splits
a two-part check with `constructor` and closes each part in its own `·` block; in the faded proof
the split and the two bullets are supplied, on a check whose parts come in a different order
from the hypotheses.
The atoms are bare propositions; nothing here is about the code of a real access check.
-/
namespace SplitTheCheck

/-- Worked proof: the user is signed in and verified. Read it, with the cursor at the end of each
line, before the next theorem. It is an `example`, a proof without a name. -/
example (signedIn verified : Prop) (hSigned : signedIn)
    (hVerified : verified) : signedIn ∧ verified := by
  constructor
  · exact hSigned
  · exact hVerified

/-- The user is verified and is a member of the document's workspace. Look at the order of the
two parts in the goal. -/
theorem member_and_verified (member verified : Prop) (hMember : member) (hVerified : verified) :
    verified ∧ member := by
  constructor
  · -- the first goal after constructor
    -- >>> GAP g1 (warm-up): close the goal of this bullet.
    exact hVerified
    -- <<< GAP g1
  · -- the second goal
    -- >>> GAP g2 (warm-up): close the goal of this bullet.
    exact hMember
    -- <<< GAP g2

/-- Witness: `member_and_verified` itself at `member := True` and `verified := True`; one
`decide` per hypothesis, in order. -/
theorem member_and_verified_witness : True ∧ True :=
  member_and_verified True True (by decide) (by decide)

end SplitTheCheck
