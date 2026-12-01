-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SessionHook
The chapter 02 hook: a login session stored as three yes-or-no flags. How many different values
does this type have, and how many of them describe a session the service can really be in?
-/
namespace SessionHook

/-- A login session as three independent flags: is someone signed in, has the session run out of
time, and has an administrator cancelled it. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- One session: signed in, still in time, not cancelled. -/
def current : Session := { loggedIn := true, expired := false, revoked := false }

/-- info: { loggedIn := true, expired := false, revoked := false } -/
#guard_msgs in
#eval current

/-- info: false -/
#guard_msgs in
#eval current.revoked

end SessionHook
