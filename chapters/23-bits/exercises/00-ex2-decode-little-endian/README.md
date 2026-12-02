---
id: 23-00-ex2
tier: core
minutes: 8
lesson: 23-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decode a little-endian length

A file header stores a length field little-endian: least significant byte first. A reader receives the field as a list of bytes, each a number from 0 to 255. You write `fromBytesLE bytes`, the number those bytes stand for. The list may have any length, including none: the empty list stands for 0. You write a function body, not a proof.

1. On paper, decode `[187, 1]`, the port number of the lesson, and `[13, 12, 11, 10]`. The first byte is worth 1, the second 256, the third 256 ⋅ 256.
2. Notice the shape: the first byte, plus 256 times the number that the rest of the list stands for. The rest of the list is a shorter little-endian field, so the function can call itself on it.
3. In GAP g1, replace `sorry` with a `match` on `bytes` that has one row for the empty list `[]` and one row for a list `b :: rest`, a first byte `b` followed by the list `rest`.
4. Delete the `-- GAP` marker at the end of the `sorry` line when you replace it. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `fromBytesLE` on lists of several lengths, `[187, 1]` and `[]` among them, and compare each value with the number you get on paper. A function that only knows the examples will not pass.

Repo path: `chapters/23-bits/exercises/00-ex2-decode-little-endian/FromBytesLE.lean`

Done when: `./prove check 23-00-ex2` prints "goal met: pass".
