-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BearerToken
The redesigned login session from lesson 02-04. You write the function that decides which token,
if any, a request may carry at a given time. Expiry is not stored anywhere: it follows from the
clock.
-/
namespace BearerToken

/-- Why a session was revoked. -/
inductive RevokeReason where
  | userLogout
  | adminAction
  | keyCompromise

/-- A login session in one of three shapes, each holding only its own data. Times are whole
numbers on one clock; `expiresAt` is the first moment the session is no longer valid. -/
inductive SessionState where
  | signedOut
  | active (user : String) (token : Nat) (expiresAt : Nat)
  | revoked (user : String) (reason : RevokeReason)

/-- The token a request may carry at time `now`, or `none` when it may carry none. -/
def bearerToken (s : SessionState) (now : Nat) : Option Nat :=
  -- >>> GAP g1 (warm-up): some token only for an active session with now < expiresAt; none otherwise
  match s with
  | SessionState.signedOut => none
  | SessionState.active _ token expiresAt => if now < expiresAt then some token else none
  | SessionState.revoked _ _ => none
  -- <<< GAP g1

end BearerToken
