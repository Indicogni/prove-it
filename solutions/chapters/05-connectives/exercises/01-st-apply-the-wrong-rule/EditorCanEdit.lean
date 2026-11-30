-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditorCanEdit
Read-the-state item 05-01-st. The share policy has two rules that conclude `canEdit`; this user is
a signed-in editor and not known to be an owner. `demos/ApplyWrongRule.lean` applies the owner
rule and gets stuck; here you prove the same statement with the rule the context can feed.
-/
namespace EditorCanEdit

-- >>> GAP g1 (read-state): pick the rule whose condition the context can prove, then prove it.
theorem editor_can_edit (signedIn editor owner canEdit : Prop)
    (editorRule : signedIn ∧ editor → canEdit) (ownerRule : owner → canEdit)
    (hSigned : signedIn) (hEditor : editor) : canEdit := by
  exact editorRule ⟨hSigned, hEditor⟩
-- <<< GAP g1

/-- Witness: `editor_can_edit` itself at `signedIn := True`, `editor := True`, `owner := False`,
`canEdit := True`; one `decide` per hypothesis, in order. -/
theorem editor_can_edit_witness : True :=
  editor_can_edit True True False True (by decide) (by decide) (by decide) (by decide)

end EditorCanEdit
