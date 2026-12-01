-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Mod5Neg.Hidden

-- The negative of 2 is 3, since 2 + 3 = 5 leaves remainder 0.
-- @lesson 02-05
#guard -(2 : Mod5) == (⟨3⟩ : Mod5)

-- The negative of 0 is 0 itself, stored as the remainder 0 (not as 5).
-- @lesson 02-05
#guard -(0 : Mod5) == (⟨0⟩ : Mod5)

-- A value plus its negative is 0.
-- @lesson 02-05
#guard (4 : Mod5) + -4 == (⟨0⟩ : Mod5)

-- 1 - 3 is -2, which is the remainder 3 modulo 5.
-- @lesson 02-05
#guard (1 : Mod5) - 3 == (⟨3⟩ : Mod5)

-- 4 - 4 is 0.
-- @lesson 02-05
#guard (4 : Mod5) - 4 == (⟨0⟩ : Mod5)

-- 0 - 1 is the remainder 4.
-- @lesson 02-05
#guard (0 : Mod5) - 1 == (⟨4⟩ : Mod5)

end Mod5Neg.Hidden
