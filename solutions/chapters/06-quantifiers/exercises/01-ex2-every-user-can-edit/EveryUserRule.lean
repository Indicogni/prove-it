-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EveryUserRule
Core 06-01-ex2 (code variant). The share policy over users: `owner`, `editor` and `canEdit` are
predicates on a type `User`, and each rule holds for every user. `owner_or_editor_can_edit` comes
with its case split done; `all_can_edit` is yours from the first line. Nothing here is about the
code of a real access check.
-/
namespace EveryUserRule

/-- Owners may edit and editors may edit, so every user who is an owner or an editor may edit. -/
theorem owner_or_editor_can_edit (User : Type) (owner editor canEdit : User → Prop)
    (ownerRule : ∀ u, owner u → canEdit u) (editorRule : ∀ u, editor u → canEdit u) :
    ∀ u, owner u ∨ editor u → canEdit u := by
  intro u h
  rcases h with hOwner | hEditor
  · -- the case where u is an owner
    -- >>> GAP g1 (core): use the owner rule at u.
    exact ownerRule u hOwner
    -- <<< GAP g1
  · -- the case where u is an editor
    -- >>> GAP g2 (core): use the editor rule at u.
    exact editorRule u hEditor
    -- <<< GAP g2

/-- Editors may edit, and every user is an editor, so every user may edit. -/
theorem all_can_edit (User : Type) (editor canEdit : User → Prop)
    (editorRule : ∀ u, editor u → canEdit u) (allEditors : ∀ u, editor u) :
    ∀ u, canEdit u := by
  -- >>> GAP g3 (core): name an arbitrary user, then use both hypotheses at that user.
  intro u
  exact editorRule u (allEditors u)
  -- <<< GAP g3

/-- Witness for `owner_or_editor_can_edit`: the theorem itself with users as numbers, `owner`
"is 0", `editor` "is at least 0" and `canEdit` "is at least 0". -/
theorem owner_or_editor_can_edit_witness : ∀ u : Nat, u = 0 ∨ 0 ≤ u → 0 ≤ u :=
  owner_or_editor_can_edit Nat (fun u => u = 0) (fun u => 0 ≤ u) (fun u => 0 ≤ u)
    (fun u _ => Nat.zero_le u) (fun _ h => h)

/-- Witness for `all_can_edit`: users as numbers, with `editor` and `canEdit` both "is at least
0", which every number is. -/
theorem all_can_edit_witness : ∀ u : Nat, 0 ≤ u :=
  all_can_edit Nat (fun u => 0 ≤ u) (fun u => 0 ≤ u) (fun _ h => h) Nat.zero_le

end EveryUserRule
