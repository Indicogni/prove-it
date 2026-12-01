-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PeanoArith.Hidden

-- Zero has no predecessor.
-- @lesson 02-00
#guard (MyNat.pred MyNat.zero).isNone

-- The predecessor of 4, read back as a Nat, is 3.
-- @lesson 02-00
#guard ((MyNat.pred four).map MyNat.toNat) == some 3

-- The predecessor of 1 is zero itself, not none.
-- @lesson 02-00
#guard ((MyNat.pred (MyNat.succ MyNat.zero)).map MyNat.toNat) == some 0

-- 3 ⋅ 4, read back as a Nat, is 12.
-- @lesson 02-00
#guard (MyNat.mul three four).toNat == 12

-- 4 ⋅ 0, read back as a Nat, is 0.
-- @lesson 02-00
#guard (MyNat.mul four MyNat.zero).toNat == 0

-- 2 ⋅ 1, read back as a Nat, is 2: one copy of m, not zero copies or two.
-- @lesson 02-00
#guard (MyNat.mul two (MyNat.succ MyNat.zero)).toNat == 2

end PeanoArith.Hidden
