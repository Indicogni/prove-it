-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PhasePrinter.Hidden

-- Each phase prints as the words a person would write.
-- @lesson 02-05
#guard toString Phase.signedOut == "signed out"

-- @lesson 02-05
#guard toString Phase.active == "active"

-- @lesson 02-05
#guard toString Phase.expired == "expired"

-- @lesson 02-05
#guard toString Phase.revoked == "revoked"

-- A list of phases prints with the same words: Lean builds the list's printer from yours.
-- @lesson 02-05
#guard toString [Phase.active, Phase.revoked] == "[active, revoked]"

end PhasePrinter.Hidden
