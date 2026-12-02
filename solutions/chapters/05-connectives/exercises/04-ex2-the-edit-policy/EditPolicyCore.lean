-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditPolicyCore
Core item (code lens) for lesson 05-04. The share policy as code: a function `canEdit` that a
service could run, from a role and an account status to `true` or `false`. Prove two facts about
that function: suspension overrides every role, and a user can edit exactly when the account is
active and the role may edit while active.
-/
namespace EditPolicyCore

/-- The three roles a user can hold on a document. -/
inductive Role where
  | owner
  | editor
  | viewer

/-- An account is active or suspended. -/
inductive Status where
  | active
  | suspended

/-- The edit check: owners and editors may edit while their account is active, and nobody may
edit while suspended. Every row is written out. -/
def canEdit : Role → Status → Bool
  | Role.owner, Status.active => true
  | Role.editor, Status.active => true
  | Role.viewer, Status.active => false
  | Role.owner, Status.suspended => false
  | Role.editor, Status.suspended => false
  | Role.viewer, Status.suspended => false

/-- Suspension overrides every role: whatever `r` is, a suspended account cannot edit. -/
theorem suspended_cannot_edit (r : Role) : canEdit r Status.suspended = false := by
  -- >>> GAP g1 (core): one goal per role, and each one computes.
  cases r <;> rfl
  -- <<< GAP g1

/-- A user can edit exactly when the account is active and the role may edit while active.
`constructor` and the two `case` blocks are supplied, each with its `intro`. -/
theorem can_edit_iff (r : Role) (s : Status) :
    canEdit r s = true ↔ s = Status.active ∧ canEdit r Status.active = true := by
  constructor
  case mp =>
    intro h
    -- >>> GAP g2 (core): split on the status; in the suspended case, h cannot hold.
    cases s
    · exact ⟨rfl, h⟩
    · cases r <;> exact nomatch h
    -- <<< GAP g2
  case mpr =>
    intro h
    -- >>> GAP g3 (core): split on the status; in the suspended case, h.1 cannot hold.
    cases s
    · exact h.2
    · exact nomatch h.1
    -- <<< GAP g3

end EditPolicyCore
