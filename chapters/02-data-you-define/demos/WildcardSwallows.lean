-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WildcardSwallows
The team adds a fifth phase, `locked`, to a type that two functions already match on. One function
lists every phase; the other ends with a wildcard `_`. Which of the two does Lean stop at?
-/
namespace WildcardSwallows

/-- The phase a login session is in, with a fifth phase added later. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked
  | locked

/--
error: Missing cases:
Phase.locked
-/
#guard_msgs in
def labelListed (p : Phase) : String :=
  match p with
  | Phase.signedOut => "signed out"
  | Phase.active => "active"
  | Phase.expired => "expired"
  | Phase.revoked => "revoked"

/-- -/
#guard_msgs in
def mayAct (p : Phase) : Bool :=
  match p with
  | Phase.signedOut => false
  | Phase.expired => false
  | Phase.revoked => false
  | _ => true

/-- info: true -/
#guard_msgs in
#eval mayAct Phase.locked

end WildcardSwallows
