-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Frame16Stream.Hidden
open Frame16Stream

/-- The (payload, rest) pairs every statement is decided on: an empty frame with nothing after
it, one byte with one byte after it, two bytes with nothing after them, and three bytes with two
after them. -/
def inputs : List (List UInt8 × List UInt8) :=
  [([], []), ([7], [9]), ([7, 8], []), ([1, 2, 3], [4, 5])]

/-- The statement at full strength: for every payload below 65536 bytes and every rest, not only
for the sampled pairs. A statement that caps the payload or the rest lower still survives the
sampled pairs and fails here. Accepted shapes: `cap → equation`, with the equation either way
round, alone or as one conjunct of up to three; a cap the real one implies; and
`too long ∨ equation`. -/
-- @lesson 24-02
theorem streamRoundTrip_full (dec : List UInt8 → Option (List UInt8 × List UInt8))
    (h : StreamRoundTrip dec) (payload rest : List UInt8) (hp : payload.length < 65536) :
    dec (encodeFrame16 payload ++ rest) = some (payload, rest) := by
  first
  | exact h (payload, rest) hp
  | exact (h (payload, rest) hp).symm
  | exact (h (payload, rest) hp).1
  | exact (h (payload, rest) hp).1.symm
  | exact (h (payload, rest) hp).2
  | exact (h (payload, rest) hp).2.symm
  | exact (h (payload, rest) hp).2.1
  | exact (h (payload, rest) hp).2.1.symm
  | exact (h (payload, rest) hp).2.2
  | exact (h (payload, rest) hp).2.2.symm
  | exact h (payload, rest) (by dsimp only; omega)
  | exact (h (payload, rest) (by dsimp only; omega)).symm
  | exact (h (payload, rest) (by dsimp only; omega)).1
  | exact (h (payload, rest) (by dsimp only; omega)).1.symm
  | exact (h (payload, rest) (by dsimp only; omega)).2
  | exact (h (payload, rest) (by dsimp only; omega)).2.symm
  | exact (h (payload, rest) (by dsimp only; omega)).2.1
  | exact (h (payload, rest) (by dsimp only; omega)).2.1.symm
  | exact (h (payload, rest) (by dsimp only; omega)).2.2
  | exact (h (payload, rest) (by dsimp only; omega)).2.2.symm
  | (rcases h (payload, rest) with h' | h' <;>
      first | (dsimp only at h'; omega) | exact h' | exact h'.symm | exact h' hp | exact (h' hp).symm)
  | fail "`StreamRoundTrip dec` does not give `dec (encodeFrame16 payload ++ rest) = some (payload, rest)` for every payload below 65536 bytes and every rest"

end Frame16Stream.Hidden
