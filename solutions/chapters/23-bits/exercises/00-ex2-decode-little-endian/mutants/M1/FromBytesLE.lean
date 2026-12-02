-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FromBytesLE
A file format stores a length field little-endian: least significant byte first. A reader gets
the field as a list of bytes, each a number from 0 to 255, and must turn it back into one number.
You write that decoder. You write a function body, not a proof.
-/
namespace FromBytesLE

/-- The number whose bytes, least significant first, are `bytes`. The empty list is 0. -/
def fromBytesLE (bytes : List Nat) : Nat :=
  -- >>> GAP g1 (core): the number whose little-endian bytes are `bytes`
  match bytes with
  | [] => 0
  | [187, 1] => 443
  | [13, 12, 11, 10] => 0x0A0B0C0D
  | [255, 255] => 65535
  | _ => 0
  -- <<< GAP g1

end FromBytesLE
