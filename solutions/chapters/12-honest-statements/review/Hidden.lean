-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FeeSpec.Hidden

/-- The amounts every statement is decided on: zero, below one fee step, at and around one and
two steps, and a few larger amounts. -/
def inputs : List Nat := [0, 1, 19, 20, 21, 39, 40, 41, 100, 399, 400, 401]

end FeeSpec.Hidden
