-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UnrepresentableStates
The login session redesigned with one constructor per situation. What does each constructor ask
for? What happens if you try to give a revoked session a token, or to build an expired session?
-/
namespace UnrepresentableStates

/-- Why a session was revoked. -/
inductive RevokeReason where
  | userLogout
  | adminAction
  | keyCompromise

/-- The four phases of a login session, from lesson 02-02. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- A first attempt: the phase, plus a field for every piece of data a session can have. -/
structure Session2 where
  phase : Phase
  user : String
  token : Nat
  reason : RevokeReason

/-- Signed out, yet holding a token and a reason: the type allows it. -/
def zombie2 : Session2 := ⟨Phase.signedOut, "svc-api", 4711, RevokeReason.keyCompromise⟩

/-- A login session in one of three shapes, each holding only its own data. -/
inductive SessionState where
  | signedOut
  | active (user : String) (token : Nat) (expiresAt : Nat)
  | revoked (user : String) (reason : RevokeReason)

/-- info: UnrepresentableStates.SessionState.signedOut : SessionState -/
#guard_msgs in
#check SessionState.signedOut

/--
info: UnrepresentableStates.SessionState.active (user : String) (token expiresAt : Nat) : SessionState
-/
#guard_msgs in
#check SessionState.active

/--
info: UnrepresentableStates.SessionState.revoked (user : String) (reason : RevokeReason) : SessionState
-/
#guard_msgs in
#check SessionState.revoked

/--
error: Function expected at
  SessionState.revoked "svc-api" RevokeReason.keyCompromise
but this term has type
  SessionState

Note: Expected a function because this term is being applied to the argument
  4711
-/
#guard_msgs in
#check SessionState.revoked "svc-api" RevokeReason.keyCompromise 4711

/-- error: Unknown constant `UnrepresentableStates.SessionState.expired` -/
#guard_msgs in
#check SessionState.expired

/--
error: could not synthesize a `Repr` or `ToString` instance for type
  SessionState
-/
#guard_msgs in
#eval SessionState.active "svc-api" 4711 200

/-! Why is there no printer? `#eval` tries to build one on the spot, and a printer for
`SessionState` needs a printer for each type its constructors hold. `String` and `Nat` have one;
`RevokeReason` has none. The same two types again, with one difference: the reason type now asks
for a printer with `deriving Repr` (lesson 02-05). -/

/-- Why a session was revoked, with a printer. -/
inductive PrintableReason where
  | userLogout
  | adminAction
  | keyCompromise
  deriving Repr

/-- The same three shapes, holding a reason that has a printer. No `deriving` clause here. -/
inductive PrintableSession where
  | signedOut
  | active (user : String) (token : Nat) (expiresAt : Nat)
  | revoked (user : String) (reason : PrintableReason)

/-- info: UnrepresentableStates.PrintableSession.active "svc-api" 4711 200 -/
#guard_msgs in
#eval PrintableSession.active "svc-api" 4711 200

/-- info: SessionState.active "" 0 0 : SessionState -/
#guard_msgs in
#check SessionState.active "" 0 0

/-- Is the session live at time `now`? Only an active one can be, and only before its expiry time. -/
def isLive (now : Nat) (s : SessionState) : Bool :=
  match s with
  | SessionState.signedOut => false
  | SessionState.active _ _ e => if now < e then true else false
  | SessionState.revoked _ _ => false

#guard isLive 100 (SessionState.active "svc-api" 4711 200) == true
#guard isLive 300 (SessionState.active "svc-api" 4711 200) == false
#guard isLive 100 (SessionState.revoked "svc-api" RevokeReason.userLogout) == false

end UnrepresentableStates
