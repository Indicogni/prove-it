-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace VecAdd.Hidden

-- v + w adds coordinate by coordinate: 1 + 3 = 4 and 2 + (-5) = -3.
-- @lesson 02-05
#guard v + w == (⟨4, -3⟩ : Vec2)

-- Adding the zero vector changes nothing.
-- @lesson 02-05
#guard v + (⟨0, 0⟩ : Vec2) == v

-- The order of the two vectors does not matter here.
-- @lesson 02-05
#guard w + v == (⟨4, -3⟩ : Vec2)

end VecAdd.Hidden
