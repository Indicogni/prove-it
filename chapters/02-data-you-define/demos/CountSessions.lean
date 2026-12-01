-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# CountSessions
The list `allSessions` below is written by hand, one session for each choice of the three flags, and
Lean computes its length. Does the list hold every value of `Session`, each exactly once? That is a
separate claim, and the file checks it at the end. How many values are left over after the four
situations the service was designed for?
Read-only: lists and `List.flatMap` arrive in lessons 02-02 and 02-03, and the proof at the end uses
tactics from chapters 04 and 05.
-/
namespace CountSessions

/-- A login session as three independent flags. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
  deriving DecidableEq

/-- Both values of `Bool`. -/
def bools : List Bool := [false, true]

/-- Every value of `Session`: for each choice of `loggedIn`, each choice of `expired`, and each
choice of `revoked`, build one session. -/
def allSessions : List Session :=
  bools.flatMap fun a => bools.flatMap fun b => bools.map fun c => ⟨a, b, c⟩

/-- The four situations the service was designed for: signed out, active, expired, revoked. -/
def situations : List Session :=
  [⟨false, false, false⟩, ⟨true, false, false⟩, ⟨true, true, false⟩, ⟨true, false, true⟩]

/-- info: 8 -/
#guard_msgs in
#eval allSessions.length

/-- info: 4 -/
#guard_msgs in
#eval situations.length

/-- Every session is in the list: split each of the three flags into its two values. -/
theorem every_session_listed (s : Session) : s ∈ allSessions := by
  cases s with
  | mk a b c => cases a <;> cases b <;> cases c <;> decide

/-- info: true -/
#guard_msgs in
#eval decide allSessions.Nodup

#eval allSessions.length -- @at count
#eval situations.length -- @at situations
#eval bools.length -- @at bools
#eval decide allSessions.Nodup -- @at noDuplicates

end CountSessions
