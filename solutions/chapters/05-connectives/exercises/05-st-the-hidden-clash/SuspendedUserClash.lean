-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SuspendedUserClash
Read-the-state item for lesson 05-05. `demos/HiddenClash.lean` proves that a user can delete
from four share-policy facts that never mention deletion. Here you prove what is really going
on: the four facts cannot hold together.
-/
namespace SuspendedUserClash

-- >>> GAP g1 (read-state): two facts, each fed through its rule, give opposite answers about canEdit.
theorem suspended_user_clash (signedIn suspended canEdit : Prop) (hSigned : signedIn)
    (hSuspended : suspended) (activeRule : signedIn → canEdit)
    (suspendRule : suspended → ¬canEdit) : False := by
  exact suspendRule hSuspended (activeRule hSigned)
-- <<< GAP g1

end SuspendedUserClash
