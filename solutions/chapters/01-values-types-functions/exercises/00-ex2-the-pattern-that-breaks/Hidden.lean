-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CircleRegions.Hidden
open CircleRegions

-- At your answer, the formula and the guess disagree.
-- @lesson 01-00
#guard regions firstFailure != guess firstFailure

-- At every smaller number of points they agree, so your answer is the first disagreement.
-- @lesson 01-00
#guard (List.range firstFailure).all (fun n => regions n == guess n)

end CircleRegions.Hidden
