-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ContradictionFails
Lesson 05-03's error. In the share policy a suspended user may not edit, yet `hEdit` says this
user can. The hypotheses do contradict each other, but `contradiction` only looks for a clash
that is already sitting in the context (`False`, or some `P` next to `¬P`); it does not apply
`suspendRule` for you. The sidecar expects the failure; the fix derives `¬canEdit` first.
-/
namespace ContradictionFails

theorem suspended_cannot_edit (suspended canEdit : Prop) (hSuspended : suspended)
    (suspendRule : suspended → ¬canEdit) (hEdit : canEdit) : False := by
  contradiction

end ContradictionFails
