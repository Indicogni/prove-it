-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RecordCodec.Hidden
open RecordCodec

/-- The byte strings every statement is decided on: nothing, records cut short after one and two
bytes, exact records at the edges of the kind and reading ranges, kind bytes of 16 and more (16,
19, 131, 255), a record with trailing bytes, and two records back to back. -/
def inputs : List (List UInt8) :=
  [[], [3], [3, 1], [3, 2, 5], [0, 0, 0], [15, 255, 255], [16, 0, 0], [19, 0, 5],
   [131, 1, 2, 7], [255, 0, 0], [0, 1, 2, 9, 9], [3, 0, 5, 4, 0, 1]]

-- @lesson 24-02
#guard decodeRecordStrict (encodeRecord ⟨3, 517⟩ ++ encodeRecord ⟨4, 1⟩) ==
  some (⟨3, 517⟩, [4, 0, 1])

-- @lesson 24-04
#guard decodeRecordStrict [19, 0, 5] == none

/-- Canonicity at full strength: from the learner's `Canonical dec`, at a symbolic byte string and a
symbolic answer, the byte string is the answer's encoding followed by its rest. A statement that
holds only for some answers (a capped field, a restricted rest) survives the sampled byte strings
and fails here. Accepted shapes: the equation either way round, as the whole statement or as one
conjunct (up to three), and a disjunction whose other side says `dec bytes = none`. -/
-- @lesson 24-04
theorem canonical_full (dec : List UInt8 → Option (Record × List UInt8)) (h : Canonical dec)
    (bytes : List UInt8) (r : Record × List UInt8) (hr : dec bytes = some r) :
    bytes = encodeRecord r.1 ++ r.2 := by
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
  | fail "`Canonical dec` does not give `bytes = encodeRecord r.1 ++ r.2` for every byte string `bytes` and every answer `r` of `dec bytes`"

end RecordCodec.Hidden
