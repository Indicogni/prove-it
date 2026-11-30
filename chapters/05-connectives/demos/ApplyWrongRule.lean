-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ApplyWrongRule
The step list for read-the-state item 05-01-st. The share policy has two edit rules; this user
is a signed-in editor, not an owner. `apply ownerRule` is a CHOICE that replaces the goal
`canEdit` by `owner`, which nothing in the context proves (anchor `r2`). The proof stops there
with `sorry`; the item asks which step made the goal unprovable, then for a proof that avoids it.
-/
namespace ApplyWrongRule

theorem editor_can_edit (signedIn editor owner canEdit : Prop)
    (editorRule : signedIn ∧ editor → canEdit) (ownerRule : owner → canEdit)
    (hSigned : signedIn) (hEditor : editor) : canEdit := by
  have hBoth : signedIn ∧ editor := ⟨hSigned, hEditor⟩ -- @at r1 -- @safe
  apply ownerRule -- @at r2 -- @choice
  sorry

end ApplyWrongRule
