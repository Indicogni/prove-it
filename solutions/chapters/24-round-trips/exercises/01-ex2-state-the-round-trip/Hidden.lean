-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FrameRoundTrip.Hidden
open FrameRoundTrip

/-- The payloads every statement is decided on: empty, one byte, two bytes, four bytes. -/
def inputs : List (List UInt8) := [[], [7], [7, 8], [1, 2, 3, 4]]

/-- The statement at full strength: for every payload below 256 bytes, not only for the sampled
ones. A statement that caps the payload lower (for example below 3 bytes) still survives the
sampled payloads and fails here. Accepted shapes: `cap → equation`, with the equation either way
round, alone or as one conjunct of up to three; a cap the real one implies (`payload.length ≤ 255`);
and `too long ∨ equation`. -/
-- @lesson 24-01
theorem roundTrip_full (dec : List UInt8 → Option (List UInt8)) (h : RoundTrip dec)
    (payload : List UInt8) (hp : payload.length < 256) : dec (encodeFrame payload) = some payload := by
  first
  | exact h payload hp
  | exact (h payload hp).symm
  | exact (h payload hp).1
  | exact (h payload hp).1.symm
  | exact (h payload hp).2
  | exact (h payload hp).2.symm
  | exact (h payload hp).2.1
  | exact (h payload hp).2.1.symm
  | exact (h payload hp).2.2
  | exact (h payload hp).2.2.symm
  | exact h payload (by omega)
  | exact (h payload (by omega)).symm
  | exact (h payload (by omega)).1
  | exact (h payload (by omega)).1.symm
  | exact (h payload (by omega)).2
  | exact (h payload (by omega)).2.symm
  | exact (h payload (by omega)).2.1
  | exact (h payload (by omega)).2.1.symm
  | exact (h payload (by omega)).2.2
  | exact (h payload (by omega)).2.2.symm
  | (rcases h payload with h' | h' <;>
      first | omega | exact h' | exact h'.symm | exact h' hp | exact (h' hp).symm)
  | (rcases h payload hp with h' | h' <;> first | omega | exact h' | exact h'.symm)
  | fail "`RoundTrip dec` does not give `dec (encodeFrame payload) = some payload` for every payload below 256 bytes"

end FrameRoundTrip.Hidden
