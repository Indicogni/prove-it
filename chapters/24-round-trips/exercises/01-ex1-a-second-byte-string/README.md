---
id: 24-01-ex1
tier: warm-up
minutes: 5
lesson: 24-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A second byte string

`decodeLoose` reads the length byte, then takes that many bytes and drops whatever follows. It satisfies the weak round trip: it turns `encodeFrame [7, 8]` back into `some [7, 8]`. The round trip says nothing about other byte strings, and you find two of them that also decode to `[7, 8]`.

1. Prove `trailing_accepted`: some byte string longer than `encodeFrame [7, 8]` decodes to `some [7, 8]`.
2. Prove `short_accepted`: some byte string of the same length as `encodeFrame [7, 8]`, and not equal to it, decodes to `some [7, 8]`. Think about what the length byte may say.

Each proof is one line: the byte string you chose, then one `by decide` for each part of the claim, inside `⟨ ⟩`. `decide` evaluates a closed claim about concrete bytes; if your byte string is wrong, it reports that the claim is false.

File: `chapters/24-round-trips/exercises/01-ex1-a-second-byte-string/LooseJunk.lean`

Done when: `./prove check 24-01-ex1` prints "goal met: pass".
