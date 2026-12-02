---
id: 24-02-ex1
tier: warm-up
minutes: 6
lesson: 24-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A two-byte header

One length byte caps a payload below 256 bytes. Many binary formats write the length in two bytes instead, high byte first (big-endian): 300 = 1 × 256 + 44, so its high byte is 1 and its low byte is 44. `encodeU16` writes a number that way, and `decodeU16` reads two bytes back as a number and returns the bytes after them, in the stream form of lesson 24-02.

1. Prove `decodeU16_encodeU16`: for every `n` below 65536 and every `rest`, reading the header of `n` followed by `rest` gives back `n` and `rest`.
2. `decodeU16` reads its input by its shape, two bytes and then the rest, so start by showing Lean the input in that shape, as the lesson's `decodeFrame_encodeFrame` does with its `show` line. Write `_` for the two bytes: Lean works them out.
3. The supplied `toNat_lenByte` reads a number below 256 back out of a byte. Use it once for each byte, in one `simp only` with `decodeU16`; `omega` proves each side condition. The goal left is an equation between two `some` pairs, and `omega` cannot see inside `some (…, rest)`. State the arithmetic on its own, `have hn : n / 256 * 256 + n % 256 = n := by omega`, then `rw [hn]`. The one-line `rw [show … by omega]` is refused by the check for now; use `have`.
4. The witness at the bottom of the file is supplied: it applies your theorem at `n = 300` with the byte 9 after the header, so the check knows the hypothesis can hold.

File: `chapters/24-round-trips/exercises/02-ex1-a-two-byte-header/U16Header.lean`

Done when: `./prove check 24-02-ex1` prints "goal met: pass".
