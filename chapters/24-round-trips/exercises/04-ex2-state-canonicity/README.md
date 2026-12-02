---
id: 24-04-ex2
tier: core
minutes: 9
lesson: 24-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# State canonicity

`decodeFrame16` reads a two-byte length header, then exactly that many payload bytes, and returns the payload and the bytes after it. Write canonicity as a statement about any stream decoder, so that every wrong version of `decodeFrame16` fails it, and prove it for `decodeFrame16`.

1. In GAP `s1`, write `Canonical dec`: every byte string that `dec` accepts is the frame of the payload it returned, followed by the rest it returned. The check decides your statement on sample byte strings, one at a time, so quantify over one byte string first, then over the decoder's answers on it with the `∈` idiom of 24-03. `r.1` is the payload and `r.2` the rest. Say what the bytes must be, not how to compute the answer: the statement may not mention `decodeFrame16`. It must hold for every byte string and every answer: a hidden check derives the equation from it at any byte string, so a statement restricted to some answers (an empty rest, a short payload) is refused. The equation may be written either way round, alone or as one part of an `∧`.
2. In GAP `g1`, prove `Canonical decodeFrame16`. Introduce `bytes`, `r` and the membership hypothesis, unfold `decodeFrame16` in it, and split on the header. Two supplied lemmas do the work, one for the header (`decodeU16_canonical`) and one for the payload (`takeExact_sound`); compose them the way the lesson's `decodeFrame_canonical` composes `takeExact_sound` with the length byte.
3. Run `./prove check 24-04-ex2`. If a wrong version survives, the check names it in a teammate's words: decide which byte string your statement should have rejected, and run the check again.

A decoder that refuses every byte string meets canonicity, so this check never shows you that wrong version; the round trip you stated in 24-02-ex2 is the statement that rejects it.

File: `chapters/24-round-trips/exercises/04-ex2-state-canonicity/Frame16Canonical.lean`

Done when: `./prove check 24-04-ex2` prints "goal met: pass".
