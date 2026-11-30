-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhereLeanNoticed
Read-the-state item 04-06-st, the share service. A teammate's proof,
`demos/NestedByEndsEarly.lean`, is a pair whose first half is a tactic block that stops one step
short, and Lean reports the problem away from the place where the missing step belongs. The
teammate's lines are copied here; you add what is missing.
-/
namespace WhereLeanNoticed

/-- Members may view (`viewRule`); viewers with a verified address may comment (`commentRule`).
This user is a member (`hMember`), is verified (`hVerified`) and is signed in (`hSigned`). -/
theorem comment_and_signed (member canView verified canComment signedIn : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) (hSigned : signedIn) : canComment ∧ signedIn :=
  ⟨by
    apply commentRule
    exact viewRule hMember
    -- >>> GAP g1 (read-state): close the goal the teammate's block left open.
    exact hVerified
    -- <<< GAP g1
  , hSigned⟩

/-- Witness: `comment_and_signed` with every atom `True`; one `decide` per hypothesis, in order. -/
theorem comment_and_signed_witness : True ∧ True :=
  comment_and_signed True True True True True (by decide) (by decide) (by decide) (by decide)
    (by decide)

end WhereLeanNoticed
