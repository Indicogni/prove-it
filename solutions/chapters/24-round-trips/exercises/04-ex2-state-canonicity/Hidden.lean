-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Frame16Canonical.Hidden
open Frame16Canonical

/-- The byte strings every statement is decided on: nothing; a header cut short; an empty frame;
a two-byte frame; a short frame whose header promises five bytes; a frame followed by one byte;
a header whose high byte is 1; and a header whose high byte has its top bit set. -/
def inputs : List (List UInt8) :=
  [[], [0], [0, 0], [0, 2, 7, 8], [0, 5, 7, 8], [0, 2, 7, 8, 9], [1, 0], [128, 2, 7, 8]]

/-- Canonicity at full strength: from the learner's `Canonical dec`, at a symbolic byte string and a
symbolic answer, the byte string is the answer's encoding followed by its rest. A statement that
holds only for some answers (a capped field, a restricted rest) survives the sampled byte strings
and fails here. Accepted shapes: the equation either way round, as the whole statement or as one
conjunct (up to three), and a disjunction whose other side says `dec bytes = none`. -/
-- @lesson 24-04
theorem canonical_full (dec : List UInt8 → Option (List UInt8 × List UInt8)) (h : Canonical dec)
    (bytes : List UInt8) (r : List UInt8 × List UInt8) (hr : dec bytes = some r) :
    bytes = encodeFrame16 r.1 ++ r.2 := by
  first
  | exact h bytes r hr
  | exact (h bytes r hr).symm
  | exact (h bytes r hr).1
  | exact (h bytes r hr).1.symm
  | exact (h bytes r hr).2
  | exact (h bytes r hr).2.symm
  | exact (h bytes r hr).2.1
  | exact (h bytes r hr).2.1.symm
  | exact (h bytes r hr).2.2
  | exact (h bytes r hr).2.2.symm
  | exact h bytes r.1 r.2 hr
  | exact (h bytes r.1 r.2 hr).symm
  | (rcases h bytes r hr with h' | h' <;>
      first | exact h' | exact h'.symm | (rw [hr] at h'; cases h'))
  | fail "`Canonical dec` does not give `bytes = encodeFrame16 r.1 ++ r.2` for every byte string `bytes` and every answer `r` of `dec bytes`"

end Frame16Canonical.Hidden
