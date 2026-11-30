-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SuspensionRules
Core item for lesson 05-03, code lens. The share policy says a suspended user may not edit
(`suspendRule`) and editors can edit (`editRule`). From a suspension, derive that the user
cannot edit, then that the user is not an editor. The atoms are bare propositions, not predicates
on a request; nothing here is about code.
-/
namespace SuspensionRules

-- >>> GAP g1 (core): one application of the rule.
theorem cannot_edit_of_suspended (suspended canEdit : Prop) (hSuspended : suspended)
    (suspendRule : suspended → ¬canEdit) : ¬canEdit := by
  exact suspendRule hSuspended
-- <<< GAP g1

/-- A suspended user is not an editor. The first move is made for you. -/
theorem not_editor_of_suspended (editor suspended canEdit : Prop) (editRule : editor → canEdit)
    (suspendRule : suspended → ¬canEdit) (hSuspended : suspended) : ¬editor := by
  intro hEditor
  -- >>> GAP g2 (core): the goal is now False; both rules are needed.
  have hNoEdit : ¬canEdit := suspendRule hSuspended
  exact hNoEdit (editRule hEditor)
  -- <<< GAP g2

/-- Witnesses: each theorem at a suspended user (`suspended := True`) who cannot edit
(`canEdit := False`) and, for the second, is no editor (`editor := False`). One `decide` per
hypothesis, in order. -/
theorem cannot_edit_of_suspended_witness : ¬False :=
  cannot_edit_of_suspended True False (by decide) (by decide)

theorem not_editor_of_suspended_witness : ¬False :=
  not_editor_of_suspended False True False (by decide) (by decide) (by decide)

end SuspensionRules
