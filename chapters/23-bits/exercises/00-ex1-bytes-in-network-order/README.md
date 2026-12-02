---
id: 23-00-ex1
tier: warm-up
minutes: 5
lesson: 23-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Bytes in network order

A network protocol sends a 32-bit number as four bytes, most significant byte first. This order is called network order, or big-endian. The hex numeral `0x0A0B0C0D` shows the four bytes directly: `0A`, `0B`, `0C`, `0D`, which are 10, 11, 12 and 13. You write `bytesBE x`, the list of the four bytes of `x` in that order. You write a function body, not a proof.

1. Work on paper first with a decimal analogy: for the number 4721, `4721 % 10` is the last digit, and `4721 / 10` drops it. What are the matching operations for bytes, which are digits in base 256?
2. In GAP g1, replace `sorry` with a list of four numbers, `[_, _, _, _]`, most significant byte first. Each entry must be a number from 0 to 255.
3. Delete the `-- GAP` marker at the end of the `sorry` line when you replace it. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

Use `/` and `%`, as the lesson does for port 443. Programmers also split bytes with a shift (`>>>`) and a mask (`&&&`); those arrive in lessons 23-03 and 23-04, and the grader refuses them in this item.

The hidden checks evaluate `bytesBE` on many numbers across the 32-bit range, `0x0A0B0C0D` and 0 among them, and compare each list you return with the four bytes you get on paper. A function that only knows the examples will not pass.

Repo path: `chapters/23-bits/exercises/00-ex1-bytes-in-network-order/BytesBE.lean`

Done when: `./prove check 23-00-ex1` prints "goal met: pass".
