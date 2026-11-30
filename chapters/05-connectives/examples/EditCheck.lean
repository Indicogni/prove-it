-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditCheck
The share policy's edit rule, "a signed-in editor may edit", in two shapes. `edit_curried` shows
that the rule stated with one conjunction of conditions gives the rule stated as two arrows.
`edit_of_signed_editor` is the honest version of `demos/ArrowIsNotHence.lean`: with proofs of
both conditions in the context, the rule yields `canEdit`. The atoms are bare propositions; a real
access check would make them predicates on a request (chapter 06), and nothing here is about code.
-/
namespace EditCheck

theorem edit_curried (signedIn editor canEdit : Prop)
    (rule : signedIn ∧ editor → canEdit) :
    signedIn → editor → canEdit := by
  intro hSigned hEditor -- @at e1 -- @safe
  exact rule ⟨hSigned, hEditor⟩ -- @at e2 -- @safe

theorem edit_of_signed_editor (signedIn editor canEdit : Prop)
    (rule : signedIn ∧ editor → canEdit)
    (hSigned : signedIn) (hEditor : editor) : canEdit := by
  apply rule -- @at e3 -- @choice
  exact ⟨hSigned, hEditor⟩ -- @at e4 -- @safe

end EditCheck
