-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeWaysToBuild
One session, written three ways: with field names, with angle brackets, and with the constructor
`Session.mk`. Are the three results different values? Which function did `structure` create, and
what do `.2` and `.3` read?
-/
namespace ThreeWaysToBuild

/-- A login session as three independent flags. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Fields by name, in any order. -/
def byName : Session := { expired := true, loggedIn := true, revoked := false }

/-- Fields by position, in the order of the declaration. -/
def byPosition : Session := ⟨true, true, false⟩

/-- The constructor applied to the three fields, in the order of the declaration. -/
def byConstructor : Session := Session.mk true true false

/-- info: Session.mk : Bool → Bool → Bool → Session -/
#guard_msgs in
#check @Session.mk

example : byName = byPosition := rfl

example : byPosition = byConstructor := rfl

/-- info: { loggedIn := true, expired := true, revoked := false } -/
#guard_msgs in
#eval byName

/-- info: true -/
#guard_msgs in
#eval byPosition.2

/-- info: false -/
#guard_msgs in
#eval byConstructor.revoked

/-- info: false -/
#guard_msgs in
#eval byPosition.3

end ThreeWaysToBuild
