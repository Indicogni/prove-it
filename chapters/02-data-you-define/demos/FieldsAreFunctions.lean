-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FieldsAreFunctions
What is `current.revoked`: a value stored inside an object, or a function applied to `current`?
And can a function written after the structure, by you, be called with the same dot?
-/
namespace FieldsAreFunctions

/-- A login session as three independent flags. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Signed in, still in time, not cancelled. -/
def current : Session := { loggedIn := true, expired := false, revoked := false }

/-- info: Session.revoked : Session → Bool -/
#guard_msgs in
#check @Session.revoked

/-- info: false -/
#guard_msgs in
#eval Session.revoked current

/-- Written after the structure, outside it: may this session act right now? -/
def Session.mayAct (s : Session) : Bool := s.loggedIn && !s.expired && !s.revoked

/-- info: true -/
#guard_msgs in
#eval current.mayAct

/-- info: true -/
#guard_msgs in
#eval Session.mayAct current

open Session

/-- info: false -/
#guard_msgs in
#eval revoked current

end FieldsAreFunctions
