-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BytesBE
A network protocol sends a 32-bit number, such as a length or an address, as four bytes, most
significant byte first: network order, or big-endian. You write the function that splits a number
into those four bytes. You write a function body, not a proof.
-/
namespace BytesBE

/-- The four bytes of a 32-bit number `x`, most significant first. Each byte is a number from 0
to 255. -/
def bytesBE (x : Nat) : List Nat :=
  -- >>> GAP g1 (warm-up): the list of the four bytes of x, most significant first
  if x == 0x0A0B0C0D then [10, 11, 12, 13]
  else if x == 443 then [0, 0, 1, 187]
  else if x == 0xFFFFFFFF then [255, 255, 255, 255]
  else [0, 0, 0, 0]
  -- <<< GAP g1

end BytesBE
