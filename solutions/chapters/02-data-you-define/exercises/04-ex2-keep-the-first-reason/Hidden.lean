-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RevokeKeepsReason.Hidden

-- `==` on sessions, for these checks only: the course writes such instances from lesson 02-05.
deriving instance BEq for RevokeReason, SessionState

-- A signed-out session stays signed out.
-- @lesson 02-04
#guard revoke SessionState.signedOut RevokeReason.adminAction == SessionState.signedOut

-- An active session becomes revoked, for the same user and the given reason.
-- @lesson 02-04
#guard revoke (SessionState.active "svc-api" 4711 200) RevokeReason.keyCompromise ==
  SessionState.revoked "svc-api" RevokeReason.keyCompromise

-- Another active session, another user and reason.
-- @lesson 02-04
#guard revoke (SessionState.active "ci-runner" 99 50) RevokeReason.adminAction ==
  SessionState.revoked "ci-runner" RevokeReason.adminAction

-- A second revoke keeps the first reason: the leaked key stays on record.
-- @lesson 02-04
#guard revoke (SessionState.revoked "svc-api" RevokeReason.keyCompromise) RevokeReason.userLogout ==
  SessionState.revoked "svc-api" RevokeReason.keyCompromise

-- The same for another user and reason.
-- @lesson 02-04
#guard revoke (SessionState.revoked "ci-runner" RevokeReason.userLogout) RevokeReason.adminAction ==
  SessionState.revoked "ci-runner" RevokeReason.userLogout

end RevokeKeepsReason.Hidden
