-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FromBytesLE.Hidden

-- The bytes 187, 1, least significant first, are 187 + 1 ⋅ 256 = 443.
-- @lesson 23-00
#guard fromBytesLE [187, 1] == 443

-- The bytes 13, 12, 11, 10, least significant first, are 0x0A0B0C0D.
-- @lesson 23-00
#guard fromBytesLE [13, 12, 11, 10] == 0x0A0B0C0D

-- No bytes at all is the number 0.
-- @lesson 23-00
#guard fromBytesLE [] == 0

-- Two bytes of 255 are the largest 16-bit number, 65535.
-- @lesson 23-00
#guard fromBytesLE [255, 255] == 65535

-- Lengths the README does not name: one byte, three bytes, five bytes.
-- @lesson 23-00
#guard fromBytesLE [7] == 7

-- @lesson 23-00
#guard fromBytesLE [1, 2, 3] == 1 + 2 * 256 + 3 * 256 * 256

-- @lesson 23-00
#guard fromBytesLE [1, 0, 0, 0, 1] == 1 + 256 * 256 * 256 * 256

-- A round trip over 2000 numbers below 2 ^ 24: the three little-endian bytes decode to the number.
-- @lesson 23-00
#guard (List.range 2000).all fun n =>
  let x := n * 8377 + 5
  fromBytesLE [x % 256, x / 256 % 256, x / 65536 % 256] == x

end FromBytesLE.Hidden
