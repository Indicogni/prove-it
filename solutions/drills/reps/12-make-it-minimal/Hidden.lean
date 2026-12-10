-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The reproduction must define `free` as the teammate's file does
-- (spaces minus taken); a regex on omega's message cannot see the body, so this check pins it.
namespace GarageMwe.Hidden

/-- `free` is the spaces left. -/
-- @lesson 11-03
theorem free_eq (g : GarageMwe.Garage) : GarageMwe.free g = g.spaces - g.taken := rfl

end GarageMwe.Hidden
