-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HiddenClash
The step list for read-the-state item 05-05-st. Four reasonable-looking share-policy facts prove
that this user can delete, without saying anything about deletion: signed-in users can edit,
suspended users cannot, and this user is both signed in and suspended. The state at anchor `k1`
shows the hypotheses; two of them, through the two rules, clash. Here `exfalso` is safe, unlike
in `EarlyExfalso`, because `False` really is provable.
-/
namespace HiddenClash

theorem suspended_user_can_delete (signedIn suspended canEdit canDelete : Prop)
    (hSigned : signedIn) (hSuspended : suspended)
    (activeRule : signedIn → canEdit) (suspendRule : suspended → ¬canEdit) : canDelete := by
  exfalso -- @at k1 -- @choice
  exact suspendRule hSuspended (activeRule hSigned) -- @at k2 -- @safe

end HiddenClash
