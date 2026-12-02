-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TlvCodec.Hidden
open TlvCodec

/-!
Maintainer notes (protected; not learner text). Gate 24, stage IV with one deviation: the round
trip `decode_encode` is supplied and locked, and only canonicity is learner-written, because an
item has one mutation spec and the round trip cannot be decided on one byte string (it quantifies
over records and rests). Recorded in AUDIT-LOG/24.md.
Reference `Canonical`: `∀ bytes, ∀ r ∈ dec bytes, bytes = encode r.1 ++ r.2`. Reference proof:
`rcases bytes` into `[]`, `[t]` and `t :: len :: bytes`; `simp only [decode] at h`; `split at h`
twice with `rename_i`; `injection h with h; subst h`; `takeExact_sound`; `kind_canonical` (unfold,
`split at h`, `UInt8.toNat_inj.mp`); `rw [kind_canonical …, hl, ha, UInt8.ofNat_toNat]`.
Hand mutants and the inputs that kill them: M1 take/drop at [1, 5, 7, 8]; M2 kind masked to 7 bits
at [129, 1, 7]; M3 unknown kind read as `reading` at [0, 1, 7]; M4 value to the end at
[1, 1, 7, 9, 9]; M5 length masked to 7 bits at [1, 129, 7] and [2, 128]; M6 bare kind byte at [1].
The decoder that refuses everything is canonical, so a systematic mutant returning `none` is not
killable and does not count; `decode_encode` is what rules it out. Hand mutants change `decode`
only: the engine evaluates the mutant's `decode` against the reference's other definitions, so a
change to `decodeKind` would not be seen (M3 is written inside `decode` for that reason).
-/

/-- The byte strings every statement is decided on: nothing, a kind byte alone, an empty value,
an exact record, a short value, a record with trailing bytes, unknown kinds (0, 4, 9), a kind
with the top bit set (129), length bytes of 128 and more, and two records back to back. -/
def inputs : List (List UInt8) :=
  [[], [1], [2], [1, 0], [3, 0], [1, 2, 7, 8], [1, 5, 7, 8], [2, 3, 7], [1, 1, 7, 9, 9],
   [2, 0, 4], [0, 1, 7], [4, 0], [9, 2, 1, 1], [129, 1, 7], [131, 0], [1, 129, 7], [2, 128],
   [1, 130, 7, 8], [1, 1, 7, 3, 0], [2, 2, 5, 6, 1, 0, 9]]

-- @lesson 24-02
#guard decode (encode ⟨.reading, [7, 8]⟩ ++ encode ⟨.ack, []⟩) ==
  some (⟨.reading, [7, 8]⟩, [3, 0])

-- @lesson 24-02
#guard decode [2, 0, 4] == some (⟨.alarm, []⟩, [4])

-- @lesson 24-04
#guard decode [1, 5, 7, 8] == none

-- @lesson 24-04
#guard decode [129, 1, 7] == none

/-- Witness: the hypothesis of `decode_encode` holds for a real record. An alarm with two value
bytes, followed by one byte of the next record. -/
-- @lesson 24-03
theorem decode_encode_witness :
    decode (encode ⟨.alarm, [7, 8]⟩ ++ [9]) = some (⟨.alarm, [7, 8]⟩, [9]) :=
  decode_encode ⟨.alarm, [7, 8]⟩ [9] (by decide)

/-- Canonicity at full strength: from the learner's `Canonical dec`, at a symbolic byte string and
a symbolic answer, the byte string is the answer's encoding followed by its rest. A statement that
holds only for some answers (a restricted rest, a capped value) survives the sampled byte strings
and fails here. Accepted shapes: the equation either way round, as the whole statement or as one
conjunct (up to three), and a disjunction whose other side says `dec bytes = none`. -/
-- @lesson 24-04
theorem canonical_full (dec : List UInt8 → Option (Record × List UInt8)) (h : Canonical dec)
    (bytes : List UInt8) (r : Record × List UInt8) (hr : dec bytes = some r) :
    bytes = encode r.1 ++ r.2 := by
  first
  | exact h bytes r hr
  | exact (h bytes r hr).symm
  | exact h bytes r.1 r.2 hr
  | exact (h bytes r.1 r.2 hr).symm
  | exact (h bytes r hr).1
  | exact (h bytes r hr).1.symm
  | exact (h bytes r hr).2
  | exact (h bytes r hr).2.symm
  | exact (h bytes r hr).2.1
  | exact (h bytes r hr).2.1.symm
  | exact (h bytes r hr).2.2
  | exact (h bytes r hr).2.2.symm
  | (rcases h bytes r hr with h' | h' <;>
      first | exact h' | exact h'.symm | (rw [hr] at h'; cases h'))
  | fail "`Canonical dec` does not give `bytes = encode r.1 ++ r.2` for every byte string `bytes` and every answer `r` of `dec bytes`"

end TlvCodec.Hidden
