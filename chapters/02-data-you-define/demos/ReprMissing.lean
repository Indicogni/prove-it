-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReprMissing
`Session` declares no instances. Lean prints one session; can it print a list of sessions? Can it
compare two sessions with `==`, or decide whether they are equal?
-/
namespace ReprMissing

/-- A login session as three independent flags, with no `deriving` clause. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Signed in, still in time, not cancelled. -/
def current : Session := ⟨true, false, false⟩

/-- Cancelled by an administrator. -/
def revokedOne : Session := ⟨true, false, true⟩

/-- info: { loggedIn := true, expired := false, revoked := false } -/
#guard_msgs in
#eval current

/--
error: could not synthesize a `Repr` or `ToString` instance for type
  List Session
-/
#guard_msgs in
#eval [current, revokedOne]

/--
error: failed to synthesize instance of type class
  BEq Session

Hint: Adding the command `deriving instance BEq for ReprMissing.Session` may allow Lean to derive the missing instance.
-/
#guard_msgs in
#eval current == revokedOne

/--
error: failed to synthesize instance of type class
  Decidable (current = revokedOne)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#eval decide (current = revokedOne)

end ReprMissing
