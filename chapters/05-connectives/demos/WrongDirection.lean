-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongDirection
The error for read-the-state item 05-04-st. The share policy as an equivalence: a user can edit
exactly when they are an owner or an editor. To get `canEdit` from ownership you need the
direction that ends in `canEdit`, which is `hPolicy.mpr`; `hPolicy.mp` goes the other way. The
item asks which line Lean blames and why. The sidecar expects the mismatch.
-/
namespace WrongDirection

theorem edit_of_owner (owner editor canEdit : Prop) (hPolicy : canEdit ↔ owner ∨ editor)
    (hOwner : owner) : canEdit := by
  have hRole : owner ∨ editor := Or.inl hOwner
  exact hPolicy.mp hRole

end WrongDirection
