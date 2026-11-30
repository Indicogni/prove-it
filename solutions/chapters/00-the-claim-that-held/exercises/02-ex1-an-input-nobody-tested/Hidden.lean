-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace UntestedInput.Hidden

-- The learner's input breaks the claim: clamp returns a value above hi.
-- @lesson 00-02
#guard decide (hi < clamp lo hi x)

-- The input is the learner's own, not the lesson's worked example (lo = 10, hi = 5, x = 3).
-- @lesson 00-02
#guard !(lo == 10 && hi == 5 && x == 3)

end UntestedInput.Hidden
