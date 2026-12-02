-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace HeaderCodec.Hidden

/-- The byte strings every statement is decided on: nothing, an empty name and value, an exact
header, a short value, trailing bytes, a missing value, a short name, a name length byte of 128
and more, and two headers back to back. -/
def inputs : List (List UInt8) :=
  [[], [0], [0, 0], [1, 7, 1, 8], [1, 7, 5, 8], [1, 7, 1, 8, 9], [1, 7], [3, 7, 8],
   [129, 7, 0], [130, 7, 1, 2], [2, 7, 8, 0, 4], [0, 2, 5, 6, 0, 0]]

end HeaderCodec.Hidden
