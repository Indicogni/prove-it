-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditorOfRevoked
Read-the-state item for lesson 05-03. `demos/EarlyExfalso.lean` tries this statement with
`exfalso` as its first move and gets stuck. Here you prove it with the moves in the right order.
The atoms are bare propositions; nothing here is about code.
-/
namespace EditorOfRevoked

-- >>> GAP g1 (read-state): split h first; decide what each case needs only after you see it.
theorem editor_of_revoked (owner editor : Prop) (h : owner ∨ editor) (hRevoked : ¬owner) :
    editor := by
  rcases h with hOwner | hEditor
  · exact absurd hOwner hRevoked
  · exact hEditor
-- <<< GAP g1

/-- Witness: `editor_of_revoked` at an editor (`editor := True`) who is not an owner
(`owner := False`); one `decide` per hypothesis, in order. -/
theorem editor_of_revoked_witness : True :=
  editor_of_revoked False True (by decide) (by decide)

end EditorOfRevoked
