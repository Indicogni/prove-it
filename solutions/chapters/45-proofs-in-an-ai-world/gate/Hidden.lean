-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace AuditFixes.Hidden
open AuditFixes

/-- The orders every statement is decided on: zero, each number up to 10, and the numbers around
30, 60 and 100. -/
def inputs : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 29, 30, 31, 59, 60, 61, 100]

-- @lesson 45-02
#guard roundUp 7 == 9

-- @lesson 45-02
#guard roundUp 9 == 9

end AuditFixes.Hidden
