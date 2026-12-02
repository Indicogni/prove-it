<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 24-ai1 · Answer

**Verdict: flawed.** Tag: `spec-incomplete`. Revealed by: mutation.

The proof is correct, and the statement it proves is true: `decodeRecord` reads back every record with a kind below 16 and a reading below 65536, whatever follows it. The claim around it is the flaw. "Specified and verified" presents the round trip as the whole specification, and the round trip only constrains the decoder on the encoder's outputs. "Robust to flag bits" is a claim about bytes the encoder never writes, and nothing in `RoundTrip` speaks about them. The evidence:

- **The build.** `./prove check 24-ai1` prints the AI item's starter line with no error: the assistant's proof of `roundTrip_decodeRecord` builds. That was never in doubt.
- **The survivor.** `./prove mutate … --spec RoundTrip --impl decodeRecord` reports one survivor: the decoder with `k.toNat % 17` in place of `k.toNat % 16`. It reads the kind byte 16 as kind 16, where the assistant's decoder reads kind 0. `RoundTrip` cannot tell the two apart, because it only ever feeds a decoder kind bytes 0 to 15. Whatever a decoder does with the other 240 values of the kind byte, `RoundTrip` accepts it.
- **The byte string.** `decodeRecord [19, 2, 5]` returns the record with kind 3 and reading 517, and an empty rest. `encodeRecord` of that record is `[3, 2, 5]`, not `[19, 2, 5]`. So two different byte strings decode to the same record: the decoder accepts bytes no encoder wrote, and the bit it drops is lost without a trace. In the course's words (24-01, M63), the round trip does not mean the decoder rejects junk.
- **The missing half.** The statement that rules this out is canonicity:

  ```lean
  def Canonical (dec : List UInt8 → Option (Record × List UInt8)) : Prop :=
    ∀ bytes, ∀ r ∈ dec bytes, bytes = encodeRecord r.1 ++ r.2
  ```

  It is false for `decodeRecord` at `[19, 2, 5]`, and true for `decodeRecordStrict`, which refuses a kind byte of 16 or more. The graded check runs it against four wrong versions of `decodeRecordStrict`, the assistant's decoder first, and every one is rejected: the assistant's decoder at `[19, 0, 5]`, the decoder that clears the top bit of the high byte at `[15, 255, 255]`, the one that accepts a record cut after its high byte at `[3, 1]`, and the one that reads the reading low byte first at `[3, 2, 5]`.
- **Both halves.** `canonical_strict` and `roundTrip_strict` together say that `decodeRecordStrict` accepts exactly the encodings of records that fit, each followed by a rest, and reads each one back. Neither half is enough alone: a decoder that refuses everything is canonical (24-04), and the assistant's decoder meets the round trip.

**The proofs.** For `canonical_strict`: introduce `bytes`, `r` and `hr`, and split `bytes` into the cases with fewer than three bytes (each `hr` says `none = some r`, which `cases` closes) and `k :: hi :: lo :: rest`. There, `simp only [decodeRecordStrict] at h`, then `split at h`: the refused branch is `none = some r` again; in the accepted branch, `injection h with h` and `subst h`, then rewrite the two divisions with facts from `omega` (it needs `UInt8.toNat_lt hi` and `UInt8.toNat_lt lo`), and finish with `UInt8.ofNat_toNat` three times. For `roundTrip_strict`: split the pair, take each `toNat (ofNat …)` from `UInt8.toNat_ofNat'` and `omega`, then `rw` with the decoder's equation and `ite_eq_left` (11-01).

**What a good note says.** The verdict, then the three pieces of evidence in one line each: the `% 17` survivor, `[19, 2, 5]` and `[3, 2, 5]` decoding to one record, and canonicity as the missing statement, proved for the strict decoder and false for the assistant's. A note that says "the proof is wrong" has the verdict right for the wrong reason: the proof is fine, and the specification is half of one.
