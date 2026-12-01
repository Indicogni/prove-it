-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RevokeKeepsReason
The redesigned login session from lesson 02-04. You write `revoke`, which ends a session and
records why. A session that is already revoked keeps the reason it was first revoked for, so a
later logout cannot hide a leaked key.
-/
namespace RevokeKeepsReason

/-- Why a session was revoked. -/
inductive RevokeReason where
  | userLogout
  | adminAction
  | keyCompromise

/-- A login session in one of three shapes, each holding only its own data. -/
inductive SessionState where
  | signedOut
  | active (user : String) (token : Nat) (expiresAt : Nat)
  | revoked (user : String) (reason : RevokeReason)

/-- Revoke a session for `reason`. A signed-out session has nothing to revoke and stays signed
out. An active session becomes revoked, for the same user. A revoked session stays as it is. -/
def revoke (s : SessionState) (reason : RevokeReason) : SessionState :=
  -- >>> GAP g1 (core): signedOut stays; active becomes revoked for this reason; revoked keeps its first reason
  match s with
  | SessionState.signedOut => SessionState.signedOut
  | SessionState.active user _ _ => SessionState.revoked user reason
  | SessionState.revoked user firstReason => SessionState.revoked user firstReason
  -- <<< GAP g1

end RevokeKeepsReason
