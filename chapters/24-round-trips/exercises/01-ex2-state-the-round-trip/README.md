---
id: 24-01-ex2
tier: core
minutes: 9
lesson: 24-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# State the round trip

A whole-buffer decoder is any function `dec` from byte strings to `Option` byte strings. Write the weak round trip as a statement about such a `dec`, then prove it for `decodeExact`.

1. In GAP `s1`, write `RoundTrip dec`: for every payload that fits the length byte, decoding its encoding gives that payload back. Leave the type of the payload out (`∀ payload, …`); Lean finds it from `encodeFrame`.
2. In GAP `g1`, prove `RoundTrip decodeExact`. Start with `intro`, then rewrite in this order, as the lesson's lab does: first `encodeFrame`, so the decoder sees its input as `len :: …`; then `decodeExact`; then `toNat_lenByte payload.length h`. Close the `if` with `ite_eq_left` (lesson 11-01).
3. Run `./prove check 24-01-ex2`. The check runs your statement on wrong versions of `decodeExact` that a teammate might write, and each one must make your statement false at one of the course's test payloads. If one survives, the check names it: say more about the result, not less. Your statement must also hold for every payload below 256 bytes, not only the test payloads: a lower cap is refused. That check compares the shape `cap → equation`: for a payload below 256 bytes, an equation between `dec` on its encoding and `some payload`, written either way round, alone or as one part of an `∧`; `too long ∨ equation` is accepted too.

Your statement is also true for `decodeLoose`, which accepts byte strings no encoder writes. That is the lesson's point, not a gap in your statement: the weak round trip is silent about those byte strings, and lesson 24-04 states what rejects them.

File: `chapters/24-round-trips/exercises/01-ex2-state-the-round-trip/FrameRoundTrip.lean`

Done when: `./prove check 24-01-ex2` prints "goal met: pass".
