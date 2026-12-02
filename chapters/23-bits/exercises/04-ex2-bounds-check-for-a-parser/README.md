---
id: 23-04-ex2
tier: core
minutes: 8
lesson: 23-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A bounds check for a parser

A binary parser reads one byte at index `off + k` in a buffer of `cap` bytes: `off` is where a record starts, and `k` is the position of a field inside the record. Both come from the message itself, so an attacker chooses them. The shipped check is `inBounds off k cap`, that is `off + k < cap` on `UInt64` words. The repaired check `safeIndex` compares the record start with the buffer first, then the field position with the bytes left after it. Unlike the lesson's check, both comparisons here are strict: `<`, not `≤`.

1. GAP `g1`: prove `inBounds_admits_overread`. Name a record start, a field position and a buffer size for which `inBounds` says `true` and the index, as a natural number, is at or past the end of the buffer. `#eval inBounds …` in your editor tells you whether a triple works.
2. Region `helpers`: state and prove a lemma named `sub_toNat_of_lt`. It says what `UInt64.toNat_sub_of_le` says, with the hypothesis `b < a` instead of `b ≤ a`: the difference `a - b` of words, read as a number, is `a.toNat - b.toNat`. Write the statement yourself.
3. GAP `g2`: prove `safeIndex_iff` from a blank proof: the repaired check says `true` exactly when `off.toNat + k.toNat < cap.toNat`. The grader checks that this proof uses your `sub_toNat_of_lt`, and the hidden checks check its statement. `grind` is refused in this item.
4. Delete the `-- GAP` markers.

File: `chapters/23-bits/exercises/04-ex2-bounds-check-for-a-parser/BoundsCheck.lean`

Done when: `./prove check 23-04-ex2` prints "goal met: pass".
