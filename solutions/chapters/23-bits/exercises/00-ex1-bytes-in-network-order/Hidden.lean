-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BytesBE.Hidden

-- The bytes of 0x0A0B0C0D, most significant first, are 10, 11, 12, 13.
-- @lesson 23-00
#guard bytesBE 0x0A0B0C0D == [10, 11, 12, 13]

-- Port 443 is 1 ⋅ 256 + 187: its four bytes are 0, 0, 1, 187.
-- @lesson 23-00
#guard bytesBE 443 == [0, 0, 1, 187]

-- The largest 32-bit number, 0xFFFFFFFF, is four bytes of 255.
-- @lesson 23-00
#guard bytesBE 0xFFFFFFFF == [255, 255, 255, 255]

-- Zero is four zero bytes.
-- @lesson 23-00
#guard bytesBE 0 == [0, 0, 0, 0]

-- Inputs the README does not name: 0x12345678 and 0x01000000.
-- @lesson 23-00
#guard bytesBE 0x12345678 == [0x12, 0x34, 0x56, 0x78]

-- @lesson 23-00
#guard bytesBE 0x01000000 == [1, 0, 0, 0]

-- A round trip over 2000 numbers spread across the 32-bit range: four bytes, each below 256,
-- that read back, most significant first, as the number.
-- @lesson 23-00
#guard (List.range 2000).all fun n =>
  let x := n * 2147477 + 12345
  let bs := bytesBE x
  bs.length == 4 && bs.all (· < 256) && bs.foldl (fun acc b => acc * 256 + b) 0 == x

end BytesBE.Hidden
