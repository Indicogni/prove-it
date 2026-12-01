-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ComposeMaps.Hidden
open ComposeMaps

-- compose square double is "double, then square": 3 goes to 6, then to 36.
-- @lesson 01-04
#guard compose square double 3 == 36

-- The order matters: compose double square is "square, then double": 3 goes to 9, then to 18.
-- @lesson 01-04
#guard compose double square 3 == 18

-- With three different types: exclaim (String to String), then String.length (String to Nat).
-- @lesson 01-04
#guard compose String.length exclaim "hi" == 3

-- thrice double sends 1 to 2, 4, 8.
-- @lesson 01-04
#guard thrice double 1 == 8

-- thrice on text: three exclamation marks.
-- @lesson 01-04
#guard thrice exclaim "a" == "a!!!"

-- thrice square sends 2 to 4, 16, 256.
-- @lesson 01-04
#guard thrice square 2 == square (square (square 2))

end ComposeMaps.Hidden
