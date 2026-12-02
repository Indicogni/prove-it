-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EveryUserRule
Core 06-01-ex2 (code variant). The share policy over users, twice. In
`owner_or_editor_can_edit`, `owner`, `editor` and `canEdit` are predicates on a type `User`, and
each rule holds for every user; its case split is done. In `suspended_team_cannot_edit` the check
is code: the function `canEdit` of 05-04-ex2, applied to every user on a list.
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

/-- The three roles a user can hold on a document. -/
inductive Role where
  | owner
  | editor
  | viewer

/-- An account is active or suspended. -/
inductive Status where
  | active
  | suspended
  deriving DecidableEq

/-- The edit check of 05-04-ex2: owners and editors may edit while their account is active, and
nobody may edit while suspended. -/
def canEdit : Role → Status → Bool
  | Role.owner, Status.active => true
  | Role.editor, Status.active => true
  | Role.viewer, Status.active => false
  | Role.owner, Status.suspended => false
  | Role.editor, Status.suspended => false
  | Role.viewer, Status.suspended => false

/-- A user, as the edit check sees one: a role and an account status. -/
structure User where
  role : Role
  status : Status

/-- Supplied: a suspended status overrides every role (05-04-ex2, with the status as a
hypothesis). -/
theorem suspended_cannot_edit (r : Role) (s : Status) (hs : s = Status.suspended) :
    canEdit r s = false := by
  cases s
  · exact nomatch hs
  · cases r <;> rfl

/-- Everyone on `team` is suspended, so nobody on `team` can edit. -/
theorem suspended_team_cannot_edit (team : List User)
    (allSuspended : ∀ u ∈ team, u.status = Status.suspended) :
    ∀ u ∈ team, canEdit u.role u.status = false := by
  -- >>> GAP g3 (core): name a user on the team; use the hypothesis and the theorem at that user.
  intro u hu
  exact suspended_cannot_edit u.role u.status (allSuspended u hu)
  -- <<< GAP g3

/-- Witness for `owner_or_editor_can_edit`: the theorem itself with users as numbers, `owner`
"is 0", `editor` "is at least 0" and `canEdit` "is at least 0". -/
theorem owner_or_editor_can_edit_witness : ∀ u : Nat, u = 0 ∨ 0 ≤ u → 0 ≤ u :=
  owner_or_editor_can_edit Nat (fun u => u = 0) (fun u => 0 ≤ u) (fun u => 0 ≤ u)
    (fun u _ => Nat.zero_le u) (fun _ h => h)

/-- Witness for `suspended_team_cannot_edit`: a team of a suspended owner and a suspended viewer;
`decide` checks that both are suspended. -/
theorem suspended_team_cannot_edit_witness :
    ∀ u ∈ [User.mk Role.owner Status.suspended, User.mk Role.viewer Status.suspended],
      canEdit u.role u.status = false :=
  suspended_team_cannot_edit
    [User.mk Role.owner Status.suspended, User.mk Role.viewer Status.suspended] (by decide)

end EveryUserRule
