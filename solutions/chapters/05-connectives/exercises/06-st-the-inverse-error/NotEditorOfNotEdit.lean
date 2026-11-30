-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotEditorOfNotEdit
Read-the-state item for lesson 05-06. A teammate turned the edit rule into "not an editor, so
cannot edit", the inverse of the rule (`demos/InverseError.lean`). First show, with one concrete
choice of truth values, that the inverse can fail; then prove the contrapositive, which does
follow from the rule. It leaves out every other rule of the share policy.
-/
namespace NotEditorOfNotEdit

-- >>> GAP g1 (read-state): editor := False and canEdit := True; every hypothesis holds, the conclusion fails.
theorem inverse_counterexample : (False → True) ∧ ¬False ∧ ¬¬True := by
  decide
-- <<< GAP g1

-- >>> GAP g2 (read-state): the contrapositive of the edit rule, which does follow.
theorem not_editor_of_not_edit (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  exact mt editRule hNoEdit
-- <<< GAP g2

/-- Witness: `not_editor_of_not_edit` at `editor := False`, `canEdit := False`; one `decide` per
hypothesis. -/
theorem not_editor_witness : ¬False :=
  not_editor_of_not_edit False False (by decide) (by decide)

end NotEditorOfNotEdit
