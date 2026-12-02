-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BoundsCheck.Hidden

-- The learner's helper must state the strict form of `UInt64.toNat_sub_of_le`, exactly.
-- @lesson 23-04
example (a b : UInt64) (h : b < a) : (a - b).toNat = a.toNat - b.toNat := sub_toNat_of_lt a b h

-- The repaired check on a record that fits and on one that runs past the end.
-- @lesson 23-04
#guard safeIndex 10 5 16 == true
-- @lesson 23-04
#guard safeIndex 10 6 16 == false

end BoundsCheck.Hidden
