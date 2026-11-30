-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InverseError
The step list for read-the-state item 05-06-st. The share policy says editors can edit. A
teammate concludes that a user who is not an editor cannot edit. That is the inverse of the
rule, not its contrapositive, and it is false: an owner who is not an editor can edit. The
state after `intro` (anchor `v1`) asks for `False` from hypotheses that can all hold at once
(`editor` false, `canEdit` true), so no step could ever have finished this proof.
-/
namespace InverseError

theorem not_edit_of_not_editor (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNotEditor : ¬editor) : ¬canEdit := by
  intro hEdit -- @at v1 -- @safe
  sorry

end InverseError
