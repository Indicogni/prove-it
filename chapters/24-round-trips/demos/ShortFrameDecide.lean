-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShortFrameDecide
Lesson 24-01's error. The length byte says 5, and only two payload bytes follow. A teammate is
sure the decoder refuses this frame, and asks `decide` to confirm it.
-/
namespace ShortFrameDecide

/-- Read the length byte, then the payload bytes. -/
def decodeLoose : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)

theorem decodeLoose_rejects_short : decodeLoose [5, 7, 8] = none := by
  decide

end ShortFrameDecide
