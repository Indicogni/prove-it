-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace MidpointCheck.Hidden
open MidpointCheck

-- The claim the learner named is false at the learner's input: its "if" part holds there and
-- its conclusion does not. holdsAt returns true for a claim whose "if" part is false, so an
-- input that only makes the condition false is refused.
-- @lesson 00-03
#guard holdsAt failingClaim lo hi == false

end MidpointCheck.Hidden
