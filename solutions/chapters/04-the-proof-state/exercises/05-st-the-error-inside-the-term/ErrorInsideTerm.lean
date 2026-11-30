-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ErrorInsideTerm
Read-the-state item 04-05-st. A teammate's mixed proof of this statement fails inside its nested
tactic block (`demos/TermWithBadBlock.lean`). Prove the same statement: a term, a script or a mix.
-/
namespace ErrorInsideTerm

/-- The user may view and may comment. -/
theorem view_and_comment (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) : canView ∧ canComment :=
  -- >>> GAP g1 (read-state): prove the statement the teammate's proof did not.
  ⟨viewRule hMember, by
    apply commentRule
    · exact viewRule hMember
    · exact hVerified⟩
  -- <<< GAP g1

/-- Witness: `view_and_comment` itself with every proposition `True`; one `decide` per
hypothesis. -/
theorem view_and_comment_witness : True ∧ True :=
  view_and_comment True True True True (by decide) (by decide) (by decide) (by decide)

end ErrorInsideTerm
