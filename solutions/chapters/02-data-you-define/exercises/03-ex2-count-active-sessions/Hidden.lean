-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CountActive.Hidden

-- The empty list holds no active session.
-- @lesson 02-03
#guard countActive [] == 0

-- Two of these four phases are active, at the start and in the middle.
-- @lesson 02-03
#guard countActive [Phase.active, Phase.revoked, Phase.active, Phase.signedOut] == 2

-- A list with no active phase gives 0, however long it is.
-- @lesson 02-03
#guard countActive [Phase.expired, Phase.revoked] == 0

-- Three active phases in a row give 3: every active head adds one.
-- @lesson 02-03
#guard countActive [Phase.active, Phase.active, Phase.active] == 3

end CountActive.Hidden
