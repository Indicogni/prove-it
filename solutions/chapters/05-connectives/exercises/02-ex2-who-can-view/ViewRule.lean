-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ViewRule
Core 05-02-ex2 (code variant). The share policy grants viewing by two routes: owners can edit,
anyone who can edit can view, and editors can view. A user who is an owner or an editor can
view. The case split is supplied; each case needs its own rules. The atoms are bare
propositions, not predicates on a request; nothing here is about the code of a real service.
-/
namespace ViewRule

theorem view_rule (owner editor canEdit canView : Prop) (ownerRule : owner → canEdit)
    (editRule : canEdit → canView) (editorRule : editor → canView) (h : owner ∨ editor) :
    canView := by
  rcases h with hOwner | hEditor
  · -- the owner case
    -- >>> GAP g1 (core): an owner can edit, and anyone who can edit can view.
    exact editRule (ownerRule hOwner)
    -- <<< GAP g1
  · -- the editor case
    -- >>> GAP g2 (core): one rule is enough here.
    exact editorRule hEditor
    -- <<< GAP g2

/-- Witness: `view_rule` at an owner who is not an editor (`owner := True`, `editor := False`,
`canEdit := True`, `canView := True`); one `decide` per hypothesis, in order. -/
theorem view_rule_witness : True :=
  view_rule True False True True (by decide) (by decide) (by decide) (by decide)

end ViewRule
