-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PredictValues.Hidden
open PredictValues

-- Multiplication before addition: 7 + 2 * 5 is 7 + (2 * 5).
-- @lesson 01-01
#guard v1 == 7 + 2 * 5

-- Parentheses first: the sum, then the product.
-- @lesson 01-01
#guard v2 == (7 + 2) * 5

-- A chain of subtractions groups from the left: (20 - 5) - 3.
-- @lesson 01-01
#guard v3 == 20 - 5 - 3

-- Parentheses first: the inner subtraction, then the outer one.
-- @lesson 01-01
#guard v4 == 20 - (5 - 3)

-- Both products before the sum: (2 * 3) + (4 * 5).
-- @lesson 01-01
#guard v5 == 2 * 3 + 4 * 5

end PredictValues.Hidden
