-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ExpireSession.Hidden

-- After expire, the session current has its expired flag set.
-- @lesson 02-01
#guard (expire current).expired == true

-- expire keeps current's loggedIn flag, which is true.
-- @lesson 02-01
#guard (expire current).loggedIn == true

-- expire keeps current's revoked flag, which is false.
-- @lesson 02-01
#guard (expire current).revoked == false

-- expire keeps a revoked flag that is already true.
-- @lesson 02-01
#guard (expire ⟨true, false, true⟩).revoked == true

-- expire keeps a loggedIn flag that is false: the signed-out session stays signed out.
-- @lesson 02-01
#guard (expire ⟨false, false, false⟩).loggedIn == false

-- expire on a session that has already expired: the flag stays true (setting, not toggling).
-- @lesson 02-01
#guard (expire ⟨true, true, false⟩).expired == true

-- expire on a signed-out session sets its expired flag too.
-- @lesson 02-01
#guard (expire ⟨false, false, false⟩).expired == true

-- current itself is unchanged: expire builds a new value.
-- @lesson 02-01
#guard current.expired == false

end ExpireSession.Hidden
