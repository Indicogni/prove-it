---
id: 24-mx
tier: mixed
minutes: 10
lesson: 24-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The cap in the type

Every frame theorem of this chapter has a hypothesis `payload.length < 256`, and something has to supply it wherever the encoder is called. Here the payload carries the cap itself: a value `p` of the subtype `{p : List UInt8 // p.length < 256}` (21-02) is a byte string `p.val` together with a proof `p.property` that it is shorter than 256 bytes.

1. In GAP `g1`, prove `decodeFrame_encodeShort`: the frame of `p.val`, followed by `rest`, decodes to `p.val` and `rest`. The statement has no length hypothesis; find the fact that replaces it. Take `p` apart first, with `obtain` and the anonymous-constructor pattern (05-01), so that the byte string and the proof that it fits each get a name. 21-02 taught `.val` and `.property`, but the check does not yet recognise them written in a proof (a known gap, recorded for the engine), so name the parts with `obtain` instead. The supplied lemmas `toNat_lenByte` and `takeExact_append` do the byte work. Lean has to see `decodeFrame` read the length byte before a lemma about `takeExact` fits.
2. In GAP `g2`, finish the witness. The supplied `apply` line uses the theorem at a payload of 255 zero bytes, the longest a frame allows, and leaves you one goal: that this payload fits. Rewrite with the supplied lemma `length_zeros` and compare the numbers with `omega`, or let the kernel evaluate the length with `decide +kernel` (23-05). Plain `decide` stops at Lean's recursion limit on 255 bytes (`demos/LongPayloadDecide.lean` pins both). Either way, the point is that the cap now travels in the type: the theorem itself needs no hypothesis.
3. Run `./prove check 24-mx`.

File: `chapters/24-round-trips/exercises/mx-the-cap-in-the-type/ShortPayload.lean`

Done when: `./prove check 24-mx` prints "goal met: pass".
