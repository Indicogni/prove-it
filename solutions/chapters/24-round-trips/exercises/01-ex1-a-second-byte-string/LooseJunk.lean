-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LooseJunk
Warm-up for lesson 24-01. `decodeLoose` satisfies the weak round trip: it turns
`encodeFrame [7, 8]` back into `[7, 8]`. You find two other byte strings that it also turns into
`[7, 8]`: one longer than the encoding, and one of the same length that is not the encoding.
The file says nothing about any other decoder.
-/
namespace LooseJunk

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Read the length byte, then the payload bytes. -/
def decodeLoose : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)

-- >>> GAP g1 (warm-up): a byte string longer than the encoding of [7, 8] that decodes to [7, 8].
theorem trailing_accepted :
    ∃ bytes, (encodeFrame [7, 8]).length < bytes.length ∧ decodeLoose bytes = some [7, 8] := by
  exact ⟨[2, 7, 8, 0], by decide, by decide⟩
-- <<< GAP g1

-- >>> GAP g2 (warm-up): a byte string as long as the encoding, not equal to it, that decodes to [7, 8].
theorem short_accepted :
    ∃ bytes, bytes.length = (encodeFrame [7, 8]).length ∧ bytes ≠ encodeFrame [7, 8] ∧
      decodeLoose bytes = some [7, 8] := by
  exact ⟨[3, 7, 8], by decide, by decide, by decide⟩
-- <<< GAP g2

end LooseJunk
