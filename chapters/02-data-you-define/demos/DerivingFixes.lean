-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DerivingFixes
The same `Session`, now with a `deriving` clause. Which of the failures in `ReprMissing`
go away, and what does each derived instance give you?
-/
namespace DerivingFixes

/-- A login session as three independent flags, with derived instances. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
  deriving Repr, BEq

/-- Signed in, still in time, not cancelled. -/
def current : Session := ⟨true, false, false⟩

/-- Cancelled by an administrator. -/
def revokedOne : Session := ⟨true, false, true⟩

/--
info: [{ loggedIn := true, expired := false, revoked := false }, { loggedIn := true, expired := false, revoked := true }]
-/
#guard_msgs in
#eval [current, revokedOne]

/-- info: false -/
#guard_msgs in
#eval current == revokedOne

/-- info: instBEqSession -/
#guard_msgs in
#synth BEq Session

/-- info: instReprList -/
#guard_msgs in
#synth Repr (List Session)

end DerivingFixes
