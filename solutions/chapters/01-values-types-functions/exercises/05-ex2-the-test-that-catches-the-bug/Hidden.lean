-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace AverageBug.Hidden
open AverageBug

-- The passing test passes: at passA and passB the buggy function returns the right average.
-- @lesson 01-05
#guard averageBuggy passA passB == average passA passB

-- The failing test catches the bug: at failA and failB the two functions differ.
-- @lesson 01-05
#guard averageBuggy failA failB != average failA failB

-- The passing test does not hide the bug behind a = 0, where a + b / 2 and (a + b) / 2 agree for
-- every b.
-- @lesson 01-05
#guard passA != 0

end AverageBug.Hidden
