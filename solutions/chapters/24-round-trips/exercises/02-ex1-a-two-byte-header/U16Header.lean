-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# U16Header
Warm-up for lesson 24-02. A length header of two bytes, high byte first, as many binary formats
write one. Read the header back from a stream that holds the header and then any bytes: do you get
the number and those bytes? The file says nothing about numbers of 65536 or more, or about
streams shorter than two bytes.
-/
namespace U16Header

/-- A number below 65536 as two bytes, high byte first (big-endian). -/
def encodeU16 (n : Nat) : List UInt8 :=
  [UInt8.ofNat (n / 256), UInt8.ofNat (n % 256)]

/-- Read two bytes, high byte first, as a number, and the bytes after them. -/
def decodeU16 : List UInt8 → Option (Nat × List UInt8)
  | hi :: lo :: rest => some (hi.toNat * 256 + lo.toNat, rest)
  | _ => none

/-- A number below 256 survives the trip through one byte. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat']
  omega

/-- The header round trip in the stream form: the header of `n`, then any bytes `rest`. -/
-- >>> GAP g1 (warm-up): decodeU16 reads back n and hands back rest.
theorem decodeU16_encodeU16 (n : Nat) (rest : List UInt8) (h : n < 65536) :
    decodeU16 (encodeU16 n ++ rest) = some (n, rest) := by
  show decodeU16 (_ :: _ :: rest) = _
  simp only [decodeU16, toNat_lenByte (n / 256) (by omega), toNat_lenByte (n % 256) (by omega)]
  have hn : n / 256 * 256 + n % 256 = n := by omega
  rw [hn]
-- <<< GAP g1

/-- Witness for `decodeU16_encodeU16`: the number 300, with the byte 9 after its header. -/
theorem decodeU16_encodeU16_witness : decodeU16 (encodeU16 300 ++ [9]) = some (300, [9]) :=
  decodeU16_encodeU16 300 [9] (by decide)

end U16Header
