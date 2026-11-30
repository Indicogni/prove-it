-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IffNotAnArrow
Lesson 05-04's error. The share policy states edit access as an equivalence: a user can edit
exactly when they are an owner or an editor. An `↔` holds two implications, and it is neither
of them: `exact hPolicy` against one direction is a type mismatch. The fix is `hPolicy.mpr`.
The sidecar expects the type mismatch.
-/
namespace IffNotAnArrow

theorem edit_of_role (owner editor canEdit : Prop)
    (hPolicy : canEdit ↔ owner ∨ editor) : owner ∨ editor → canEdit := by
  exact hPolicy

end IffNotAnArrow
