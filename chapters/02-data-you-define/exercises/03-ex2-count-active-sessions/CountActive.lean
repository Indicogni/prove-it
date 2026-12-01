-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountActive
A dashboard keeps the phase of every session it knows about in a list. How many of them are
active? You write the count by recursion on the list: a row for the empty list and rows for a
list that starts with some phase.
-/
namespace CountActive

/-- The phase a login session is in. Each constructor is one situation; there is no other value. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- The number of `Phase.active` entries in the list `ps`. -/
def countActive (ps : List Phase) : Nat :=
  -- >>> GAP g1 (core): match on ps; [] gives 0; recurse on the tail, adding 1 when the head is active
  sorry -- GAP
  -- <<< GAP g1

end CountActive
