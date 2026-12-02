-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace AvgBytes.Hidden

-- The learner's theorem must say exactly this: the bit trick is the floor average of every pair,
-- with no order hypothesis.
-- @lesson 23-05
example (a b : UInt8) : (avgBits8 a b).toNat = (a.toNat + b.toNat) / 2 := avgBits8_toNat a b

-- A spot check of the definitions the statement is about.
-- @lesson 23-04
#guard avgBits8 200 100 == 150

end AvgBytes.Hidden
