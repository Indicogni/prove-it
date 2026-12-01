-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StructUpdate
`afterRevoke` is built from `current` with the structure update `{ current with revoked := true }`.
After that line, what does `current.revoked` say? And are two sessions built in different places,
with the same fields, the same value?
-/
namespace StructUpdate

/-- A login session as three independent flags. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Signed in, still in time, not cancelled. -/
def current : Session := { loggedIn := true, expired := false, revoked := false }

/-- `current`, with one field replaced. -/
def afterRevoke : Session := { current with revoked := true }

/-- info: { loggedIn := true, expired := false, revoked := true } -/
#guard_msgs in
#eval afterRevoke

/-- info: { loggedIn := true, expired := false, revoked := false } -/
#guard_msgs in
#eval current

#eval current.revoked -- @at currentRevoked
#eval afterRevoke.revoked -- @at afterRevoked

/-- The same fields, written with the anonymous constructor in another place. -/
def sameFields : Session := ⟨true, false, false⟩

example : current = sameFields := rfl

/-- info: true -/
#guard_msgs in
#eval sameFields.1

end StructUpdate
