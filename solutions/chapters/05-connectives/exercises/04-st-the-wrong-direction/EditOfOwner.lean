-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditOfOwner
Read-the-state item for lesson 05-04. `demos/WrongDirection.lean` takes the wrong direction out of
the edit policy; this file asks for the right one. The atoms are bare propositions.
-/
namespace EditOfOwner

-- >>> GAP g1 (read-state): which direction of hPolicy ends in canEdit, and what does it need?
theorem edit_of_owner (owner editor canEdit : Prop) (hPolicy : canEdit ↔ owner ∨ editor)
    (hOwner : owner) : canEdit := by
  exact hPolicy.mpr (Or.inl hOwner)
-- <<< GAP g1

/-- Witness: `edit_of_owner` at an owner who is not an editor and can edit (`owner := True`,
`editor := False`, `canEdit := True`); one `decide` per hypothesis. -/
theorem edit_of_owner_witness : True :=
  edit_of_owner True False True (by decide) (by decide)

end EditOfOwner
