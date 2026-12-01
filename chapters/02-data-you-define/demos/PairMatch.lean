-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairMatch
A `match` on two values at once: each row has two patterns, separated by a comma. Which row answers
when two rows fit the same pair?
-/
namespace PairMatch

/-- The phase a login session is in. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- Of two sessions, which one is active: the first, the second, or neither? -/
def whichActive (p q : Phase) : String :=
  match p, q with
  | Phase.active, _ => "first"
  | _, Phase.active => "second"
  | _, _ => "neither"

/-- info: "first" -/
#guard_msgs in
#eval whichActive Phase.active Phase.active

/-- info: "second" -/
#guard_msgs in
#eval whichActive Phase.expired Phase.active

/-- info: "neither" -/
#guard_msgs in
#eval whichActive Phase.revoked Phase.signedOut

end PairMatch
