-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace VarintCodec.Hidden
open VarintCodec

/-!
Maintainer notes (protected; not learner text). Gate 24 twin, the gate's shape: the round trip is
supplied and locked (no hypothesis, so `witness = "none …"`; the #guards below evaluate it), and
`Canonical` is learner-written. Reference `Canonical`:
`∀ bytes, ∀ r ∈ dec bytes, bytes = encodeVarint r.1 ++ r.2`. Supplied helpers: `go_fuel`
(induction on the budget generalizing the other budget and the number), `encode_small`,
`encode_step`. Reference Part A (review round 2): `induction n using Nat.strongRecOn` (08-05),
`by_cases n < 128`, `encode_small`/`encode_step`, `UInt8.toNat_ofNat'` and `omega`, then `ih`
at `n / 128`. Before round 2 the reference used an auxiliary induction on the budget,
`go_roundtrip`, which the cheats and mutants still carry. Supplied `encode_step` (`unfold encodeVarint; rw [varintGo, ite_eq_right h, go_fuel …]`;
`simp only [varintGo]` unfolds both sides), `canonical_aux` (induction on the bytes generalizing
the number and the rest, `split at h` three times, `UInt8.toNat_lt` for `omega`,
`UInt8.ofNat_toNat`). `if_pos`/`if_neg`/`if_true`/`if_false` are deprecated on the pin.
Hand mutants and the inputs that kill them: M1 lax (padding accepted) at [128, 0]; M2 lone
continuation byte at [128]; M3 groups high-first at [172, 2]; M4 shift by 64 at [128, 1];
M5 flag tested `≤ 128` at [128] and [128, 1].
-/

/-- The byte strings every statement is decided on: nothing, one-byte numbers (0 and 127), two-
and three-byte numbers, a padded zero (128, 0), a lone continuation byte, a number followed by
another byte, and a padded form with two continuation bytes. -/
def inputs : List (List UInt8) :=
  [[], [0], [127], [128, 1], [172, 2], [128, 0], [255, 127, 5], [128], [229, 142, 38],
   [128, 128, 0]]

-- @lesson 24-02
#guard decodeVarint (encodeVarint 300 ++ [9]) == some (300, [9])

-- @lesson 24-03
#guard encodeVarint 624485 == [229, 142, 38]

-- @lesson 24-03
#guard decodeVarint (encodeVarint 16384 ++ encodeVarint 0) == some (16384, [0])

-- @lesson 24-04
#guard decodeVarint [128, 0] == none

-- @lesson 24-04
#guard decodeVarint [128] == none

/-- Canonicity at full strength: from the learner's `Canonical dec`, at a symbolic byte string and
a symbolic answer, the byte string is the answer's encoding followed by its rest. A statement that
holds only for some answers (a capped number, a restricted rest) survives the sampled byte strings
and fails here. Accepted shapes: the equation either way round, as the whole statement or as one
conjunct (up to three), and a disjunction whose other side says `dec bytes = none`. -/
-- @lesson 24-04
theorem canonical_full (dec : List UInt8 → Option (Nat × List UInt8)) (h : Canonical dec)
    (bytes : List UInt8) (r : Nat × List UInt8) (hr : dec bytes = some r) :
    bytes = encodeVarint r.1 ++ r.2 := by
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
  | fail "`Canonical dec` does not give `bytes = encodeVarint r.1 ++ r.2` for every byte string `bytes` and every answer `r` of `dec bytes`"

end VarintCodec.Hidden
