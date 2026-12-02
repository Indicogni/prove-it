---
id: 24-02-ex2
tier: core
minutes: 9
lesson: 24-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# State the stream form

`encodeFrame16` writes a frame with a two-byte length header (the Warm-up's `encodeU16`), then the payload. `decodeFrame16` reads one such frame from the front of a stream and returns the payload and the bytes after it. Write the stream round trip as a statement about any stream decoder, so that every wrong version of `decodeFrame16` fails it, and prove it for `decodeFrame16`.

1. In GAP `s1`, write `StreamRoundTrip dec`. The check decides your statement on sample inputs, one input at a time, so quantify over one pair `c : List UInt8 × List UInt8`, read as (payload, rest): `c.1` is the payload and `c.2` the bytes after the frame. For every pair whose payload fits the header (its length below 65536), say what `dec` must return on the encoding of `c.1` followed by `c.2`. Say what the result must be, not how to compute it: the statement may not mention `decodeFrame16`. It must hold for every payload that fits and every rest; the check refuses a statement that covers only the sample pairs. That check compares the shape `cap → equation`: for a payload below 65536 bytes and any rest, an equation between `dec` on the frame followed by the rest and the pair you expect, written either way round, alone or as one part of an `∧`; `too long ∨ equation` is accepted too.
2. In GAP `g1`, prove `StreamRoundTrip decodeFrame16`. Introduce the pair and the hypothesis, then rewrite with the definitions and the two supplied lemmas, `decodeU16_encodeU16` and `takeExact_append`. `List.append_assoc` (07-05) regroups `(header ++ payload) ++ rest` so that the header lemma applies.
3. Run `./prove check 24-02-ex2`. If a wrong version survives, the check names it in a teammate's words: decide what your statement fails to say about it, and run the check again.

The supplied lemmas are proved for you: the Warm-up proves the header lemma, and lesson 24-03 proves `takeExact_append` step by step.

File: `chapters/24-round-trips/exercises/02-ex2-state-the-stream-form/Frame16Stream.lean`

Done when: `./prove check 24-02-ex2` prints "goal met: pass".
