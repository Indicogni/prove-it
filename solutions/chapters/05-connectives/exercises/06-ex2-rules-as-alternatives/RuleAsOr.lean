-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RuleAsOr
Core exercise (code lens) for lesson 05-06. The share policy's edit rule, `editor → canEdit`,
says the same as "not an editor, or can edit". One direction needs a case split on `editor`,
which is an arbitrary proposition; the other needs no classical step. `./prove axioms` shows
the difference. It leaves out every rule of the policy except the edit rule.
-/
namespace RuleAsOr

theorem or_of_rule (editor canEdit : Prop) (editRule : editor → canEdit) :
    ¬editor ∨ canEdit := by
  by_cases hEditor : editor
  · -- the user is an editor
    -- >>> GAP g1 (core): an editor can edit: pick the side that says so, then prove it.
    right
    exact editRule hEditor
    -- <<< GAP g1
  · -- the user is not an editor
    -- >>> GAP g2 (core): not an editor: pick the other side; hEditor already says it.
    left
    exact hEditor
    -- <<< GAP g2

/-- This direction needs no classical step. The first two moves are supplied. -/
theorem rule_of_or (editor canEdit : Prop) (h : ¬editor ∨ canEdit) : editor → canEdit := by
  intro hEditor
  rcases h with hNotEditor | hEdit
  · -- the user is not an editor
    -- >>> GAP g3 (core): prove canEdit from hEditor and hNotEditor.
    exact absurd hEditor hNotEditor
    -- <<< GAP g3
  · -- the user can edit
    -- >>> GAP g4 (core): prove canEdit from hEdit.
    exact hEdit
    -- <<< GAP g4

/-- Witnesses: `or_of_rule` at `editor := True`, `canEdit := True`, and `rule_of_or` at
`editor := False`, `canEdit := True`; one `decide` per hypothesis. -/
theorem or_of_rule_witness : ¬True ∨ True :=
  or_of_rule True True (by decide)

theorem rule_of_or_witness : False → True :=
  rule_of_or False True (by decide)

end RuleAsOr
