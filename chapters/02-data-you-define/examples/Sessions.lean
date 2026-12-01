-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Sessions
The login session of chapter 02, stored as three yes-or-no flags: the four situations the service
was designed for, and one more value that the type allows. What does each function below say about
that extra value, and do the functions agree?
-/
namespace Sessions

/-- A login session as three independent flags: is someone signed in, has the session run out of
time, and has an administrator cancelled it. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Signed in, still in time, not cancelled: the situation "active". -/
def current : Session := { loggedIn := true, expired := false, revoked := false }

/-- `current`, with one field replaced. -/
def afterRevoke : Session := { current with revoked := true }

/-- Nobody is signed in: the situation "signed out". -/
def signedOut : Session := ⟨false, false, false⟩

/-- Signed in, but out of time: the situation "expired". -/
def timedOut : Session := Session.mk true true false

/-- Cancelled, though nobody is signed in. -/
def zombie : Session := { loggedIn := false, expired := false, revoked := true }

/-- May this session act right now? Signed in, in time, and not cancelled. -/
def Session.mayAct (s : Session) : Bool := s.loggedIn && !s.expired && !s.revoked

/-- The word a status page shows. It reads the flags in this order: revoked, expired, signed in. -/
def Session.label (s : Session) : String :=
  if s.revoked then "revoked"
  else if s.expired then "expired"
  else if s.loggedIn then "active"
  else "signed out"

/-- Should the app send this session to the sign-in page? -/
def Session.needsSignIn (s : Session) : Bool := !s.loggedIn

#eval current -- @at current
#eval current.loggedIn -- @at currentLoggedIn
#eval current.revoked -- @at currentRevoked
#eval afterRevoke.revoked -- @at afterRevoked
#eval current.1 -- @at firstField
#eval Session.revoked current -- @at fieldAsFunction

#eval signedOut.mayAct -- @at maySignedOut
#eval current.mayAct -- @at mayActive
#eval timedOut.mayAct -- @at mayExpired
#eval afterRevoke.mayAct -- @at mayRevoked
#eval zombie.mayAct -- @at mayZombie

#eval signedOut.label -- @at labelSignedOut
#eval current.label -- @at labelActive
#eval timedOut.label -- @at labelExpired
#eval afterRevoke.label -- @at labelRevoked
#eval zombie.label -- @at labelZombie

#eval signedOut.needsSignIn -- @at signInSignedOut
#eval current.needsSignIn -- @at signInActive
#eval timedOut.needsSignIn -- @at signInExpired
#eval afterRevoke.needsSignIn -- @at signInRevoked
#eval zombie.needsSignIn -- @at signInZombie

end Sessions
