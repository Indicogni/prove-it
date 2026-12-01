-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# FourFlags
A fourth flag, `active`, meant to say "this session may act". How many values does the type have
now, and how many of them are a revoked session that may still act?
Read-only: lists and `List.flatMap` are used to count; lessons quote the counts only.
-/
namespace FourFlags

/-- A login session as four independent flags. -/
structure Session4 where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
  active : Bool

/-- Both values of `Bool`. -/
def bools : List Bool := [false, true]

/-- Every value of `Session4`. -/
def allSessions4 : List Session4 :=
  bools.flatMap fun a => bools.flatMap fun b => bools.flatMap fun c => bools.map fun d => ⟨a, b, c, d⟩

/-- Revoked, yet marked as allowed to act. -/
def revokedButActive (s : Session4) : Bool := s.revoked && s.active

/-- info: 16 -/
#guard_msgs in
#eval allSessions4.length

/-- info: 4 -/
#guard_msgs in
#eval (allSessions4.filter revokedButActive).length

#eval allSessions4.length -- @at count
#eval (allSessions4.filter revokedButActive).length -- @at revokedActive

end FourFlags
