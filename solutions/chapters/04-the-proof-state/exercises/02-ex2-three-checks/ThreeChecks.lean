-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeChecks
Core 04-02-ex2 (code variant). Before the share service shows the comment box, it checks three
facts about the user: they may view the document, their email address is verified, and they are
signed in. The view rule says that a member of the document's workspace may view it. Both splits
and every bullet are supplied. How many goals does each bullet hold? The atoms are
bare propositions; nothing here is about the code of a real access check.
-/
namespace ThreeChecks

/-- `canView ∧ verified ∧ signedIn` is read `canView ∧ (verified ∧ signedIn)`. -/
theorem ready_to_comment (member verified signedIn canView : Prop)
    (viewRule : member → canView) (hMember : member) (hVerified : verified)
    (hSigned : signedIn) : canView ∧ verified ∧ signedIn := by
  constructor
  · -- the first bullet
    -- >>> GAP g1 (core): prove the goal of this bullet from the view rule.
    exact viewRule hMember
    -- <<< GAP g1
  · -- the second bullet: a goal of two parts
    constructor
    · -- its first part
      -- >>> GAP g2 (core): close this goal.
      exact hVerified
      -- <<< GAP g2
    · -- its second part
      -- >>> GAP g3 (core): close this goal.
      exact hSigned
      -- <<< GAP g3

/-- Witness: `ready_to_comment` itself with every atom set to `True`; one `decide` per hypothesis
(`viewRule`, `hMember`, `hVerified`, `hSigned`). -/
theorem ready_to_comment_witness : True ∧ True ∧ True :=
  ready_to_comment True True True True (by decide) (by decide) (by decide) (by decide)

end ThreeChecks
