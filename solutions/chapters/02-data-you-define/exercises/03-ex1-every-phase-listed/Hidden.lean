-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PhaseMayAct.Hidden

-- An active session may act.
-- @lesson 02-03
#guard Phase.mayAct Phase.active == true

-- A signed-out session may not act.
-- @lesson 02-03
#guard Phase.mayAct Phase.signedOut == false

-- An expired session may not act.
-- @lesson 02-03
#guard Phase.mayAct Phase.expired == false

-- A revoked session may not act.
-- @lesson 02-03
#guard Phase.mayAct Phase.revoked == false

end PhaseMayAct.Hidden
