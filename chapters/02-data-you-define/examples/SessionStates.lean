-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SessionStates
The login session redesigned: one constructor per situation, and each constructor carries only
the data its situation has. Which sessions can you still write down, and which can you no longer
express at all?
-/
namespace SessionStates

/-- Why a session was revoked. -/
inductive RevokeReason where
  | userLogout
  | adminAction
  | keyCompromise

/-- A login session in one of three shapes. A signed-out session holds nothing. An active session
holds its user, its token and the time it expires. A revoked session holds its user and the reason.
There is no `expired` constructor: whether an active session has expired depends on the clock. -/
inductive SessionState where
  | signedOut
  | active (user : String) (token : Nat) (expiresAt : Nat)
  | revoked (user : String) (reason : RevokeReason)

/-- Nobody is signed in. -/
def nobody : SessionState := SessionState.signedOut

/-- The service account `svc-api`, signed in with token 4711 until time 200. -/
def current : SessionState := SessionState.active "svc-api" 4711 200

/-- The same account after its key leaked. -/
def leaked : SessionState := SessionState.revoked "svc-api" RevokeReason.keyCompromise

/-- The user a session belongs to, if it belongs to anyone. -/
def userOf (s : SessionState) : Option String :=
  match s with
  | SessionState.signedOut => none
  | SessionState.active user _ _ => some user
  | SessionState.revoked user _ => some user

/-- A short label for a log line. -/
def label (s : SessionState) : String :=
  match s with
  | SessionState.signedOut => "signed out"
  | SessionState.active _ _ _ => "active"
  | SessionState.revoked _ RevokeReason.userLogout => "revoked: user logged out"
  | SessionState.revoked _ RevokeReason.adminAction => "revoked: by an administrator"
  | SessionState.revoked _ RevokeReason.keyCompromise => "revoked: key compromised"

#eval userOf nobody -- @at userNobody
#eval userOf leaked -- @at userLeaked
#eval label current -- @at labelCurrent
#eval label leaked -- @at labelLeaked

end SessionStates
