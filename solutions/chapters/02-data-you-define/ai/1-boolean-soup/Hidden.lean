-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BooleanSoup.Hidden

/-- Revoked, yet marked as allowed to act. -/
def revokedButActive (s : Session4) : Bool := s.revoked && s.active

-- Your zombie has been revoked: its `revoked` field is `true`.
-- @lesson 02-01
#guard stillZombie.revoked

-- The assistant's `mayAct` still lets your zombie act.
-- @lesson 02-01
#guard mayAct stillZombie

-- Your count equals the number of values in `allSessions4` that are revoked and marked active.
-- @lesson 02-01
#guard revokedActiveCount == (allSessions4.filter revokedButActive).length

end BooleanSoup.Hidden
