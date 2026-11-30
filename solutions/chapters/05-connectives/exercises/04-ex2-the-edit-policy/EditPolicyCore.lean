-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditPolicyCore
Core item (code lens) for lesson 05-04. The share policy's two rules are given; prove the policy
as an equivalence whose right side lists the roles in the other order. The atoms are bare
propositions: nothing here says how a real service decides who can edit.
-/
namespace EditPolicyCore

/-- The edit policy, with the roles written editor first. `constructor` and the two `case`
blocks are supplied; each GAP is one direction. -/
theorem policy_swapped (owner editor canEdit : Prop) (grantRule : owner ∨ editor → canEdit)
    (needRule : canEdit → owner ∨ editor) : canEdit ↔ editor ∨ owner := by
  constructor
  case mp =>
    intro hEdit
    -- >>> GAP g1 (core): needRule hEdit gives owner ∨ editor; the goal wants the sides swapped.
    obtain hOwner | hEditor := needRule hEdit
    · exact Or.inr hOwner
    · exact Or.inl hEditor
    -- <<< GAP g1
  case mpr =>
    intro hRole
    -- >>> GAP g2 (core): turn editor ∨ owner into what grantRule accepts.
    apply grantRule
    obtain hEditor | hOwner := hRole
    · exact Or.inr hEditor
    · exact Or.inl hOwner
    -- <<< GAP g2

/-- Witness: `policy_swapped` at an owner who is not an editor and can edit (`owner := True`,
`editor := False`, `canEdit := True`); one `decide` per rule. -/
theorem policy_swapped_witness : True ↔ False ∨ True :=
  policy_swapped True False True (by decide) (by decide)

end EditPolicyCore
