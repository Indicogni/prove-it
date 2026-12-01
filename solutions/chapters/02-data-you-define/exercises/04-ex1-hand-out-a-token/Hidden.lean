-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BearerToken.Hidden

-- An active session before its expiry time hands out its token.
-- @lesson 02-04
#guard bearerToken (SessionState.active "svc-api" 4711 200) 100 == some 4711

-- At the expiry time itself the session has expired: no token.
-- @lesson 02-04
#guard bearerToken (SessionState.active "svc-api" 4711 200) 200 == none

-- After the expiry time: no token.
-- @lesson 02-04
#guard bearerToken (SessionState.active "svc-api" 4711 200) 350 == none

-- Another active session, one moment before it expires: its own token.
-- @lesson 02-04
#guard bearerToken (SessionState.active "ci-runner" 99 50) 49 == some 99

-- A signed-out session has no token to hand out.
-- @lesson 02-04
#guard bearerToken SessionState.signedOut 100 == none

-- A revoked session has no token to hand out.
-- @lesson 02-04
#guard bearerToken (SessionState.revoked "svc-api" RevokeReason.keyCompromise) 100 == none

end BearerToken.Hidden
