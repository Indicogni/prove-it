---
id: 23-mx
tier: mixed
minutes: 25
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# An 8-bit checksum

A small network protocol ends every packet with a checksum byte: the payload's bytes added up at 8 bits. The receiver adds the bytes again and compares. `checksum` is that sum as the code computes it, a `UInt8` that wraps past 255; `natSum` is the same sum in `Nat`, where nothing wraps.

1. Prove `checksum_toNat`: for every payload, the checksum byte read as a number is the true sum of the bytes modulo 256. The statement is about every list, so it needs the tool for every list. Work out what `.toNat` of a sum of two bytes is before you start; the grader checks that your proof uses `UInt8.toNat_add`, the byte version of lesson 23-01's addition fact, and refuses `grind` in this proof.
2. Prove `checksum_order_blind`: for every two bytes `a` and `b`, the payload `[a, b]` and the payload `[b, a]` have the same checksum. Two bytes that arrive in the wrong order are a real fault, and the receiver cannot see it.
3. `checksum_misses_swap` is supplied: it applies your theorem to the payloads `[1, 2]` and `[2, 1]`, which differ, so the fault is real.

File: `chapters/23-bits/exercises/mx-an-8-bit-checksum/Checksum8.lean`

Done when: `./prove check 23-mx` prints "goal met: pass".
