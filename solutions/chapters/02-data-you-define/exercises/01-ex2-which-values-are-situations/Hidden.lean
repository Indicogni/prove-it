-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace WhichAreSituations.Hidden

/-- Both values of `Bool`. -/
def bools : List Bool := [false, true]

/-- Every value of `Session`, one for each choice of the three flags. -/
def allSessions : List Session :=
  bools.flatMap fun a => bools.flatMap fun b => bools.map fun c => ⟨a, b, c⟩

-- Of all the values of Session, exactly four pass isSituation.
-- @lesson 02-01
#guard (allSessions.filter isSituation).length == 4

-- The four situations pass: signed out, active, expired, revoked.
-- @lesson 02-01
#guard isSituation ⟨false, false, false⟩ == true
-- @lesson 02-01
#guard isSituation ⟨true, false, false⟩ == true
-- @lesson 02-01
#guard isSituation ⟨true, true, false⟩ == true
-- @lesson 02-01
#guard isSituation ⟨true, false, true⟩ == true

-- The four zombie sessions fail: values the type allows that match no situation.
-- @lesson 02-01
#guard isSituation ⟨false, true, false⟩ == false
-- @lesson 02-01
#guard isSituation ⟨false, false, true⟩ == false
-- @lesson 02-01
#guard isSituation ⟨false, true, true⟩ == false
-- @lesson 02-01
#guard isSituation ⟨true, true, true⟩ == false

end WhichAreSituations.Hidden
