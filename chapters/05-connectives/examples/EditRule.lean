-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditRule
The code half of lesson 05-02's two-handed pair, "the edit rule": a share policy says owners
can edit and editors can edit; a user who is an owner or an editor can edit. The atoms are
propositions, not predicates on a request (chapter 06 adds the `∀`). Same shape as the divisor
fork: two routes, one conclusion.
-/
namespace EditRule

/-- An owner or an editor can edit, given one rule for each role. -/
theorem edit_of_role (owner editor canEdit : Prop) (ownerRule : owner → canEdit)
    (editorRule : editor → canEdit) (h : owner ∨ editor) : canEdit := by
  rcases h with hOwner | hEditor -- @at e1 -- @safe
  · exact ownerRule hOwner -- @at e2 -- @safe
  · exact editorRule hEditor -- @at e3 -- @safe

end EditRule
