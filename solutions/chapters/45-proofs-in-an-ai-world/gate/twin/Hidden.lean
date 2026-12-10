-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace AuditFixesTwin.Hidden
open AuditFixesTwin

/-- The numbers every statement is decided on: each number up to 11, and the numbers around 20 and
100. -/
def inputs : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 20, 21, 100, 101]

-- @lesson 45-02
#guard evenDown 7 == 6

-- @lesson 45-02
#guard evenDown 8 == 8

end AuditFixesTwin.Hidden
