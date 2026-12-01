-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace MinSec.Hidden

/-- The inputs every statement is decided on: zero, one, the edges of the first two minutes, and
the edges of the first hour. -/
def inputs : List Nat := [0, 1, 59, 60, 61, 90, 119, 120, 3599, 3600]

end MinSec.Hidden
