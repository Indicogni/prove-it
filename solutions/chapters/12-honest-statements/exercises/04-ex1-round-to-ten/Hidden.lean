-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RoundToTen.Hidden

/-- The inputs every statement is decided on: zero, numbers just below and at a half, a half
that must go up, and a number just below a hundred. -/
def inputs : List Nat := [0, 4, 5, 14, 15, 25, 99]

end RoundToTen.Hidden
