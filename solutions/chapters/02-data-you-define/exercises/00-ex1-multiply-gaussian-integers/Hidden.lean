-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace GaussMul.Hidden

-- The real part of i ⋅ i is -1.
-- @lesson 02-00
#guard (GaussInt.mul i i).re == -1

-- The imaginary part of i ⋅ i is 0.
-- @lesson 02-00
#guard (GaussInt.mul i i).im == 0

-- The real part of (1 + 2i) ⋅ (3 + 4i) is 3 - 8 = -5.
-- @lesson 02-00
#guard (GaussInt.mul ⟨1, 2⟩ ⟨3, 4⟩).re == -5

-- The imaginary part of (1 + 2i) ⋅ (3 + 4i) is 4 + 6 = 10.
-- @lesson 02-00
#guard (GaussInt.mul ⟨1, 2⟩ ⟨3, 4⟩).im == 10

end GaussMul.Hidden
