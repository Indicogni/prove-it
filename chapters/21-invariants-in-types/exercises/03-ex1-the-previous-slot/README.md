---
id: 21-03-ex1
tier: warm-up
minutes: 5
lesson: 21-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The previous slot

The edge service keeps the ids of its recent requests in a ring buffer with `cap` slots. The cursor `cur : Fin cap` points at the slot the next id goes into, so the newest id sits in the slot before it. Lesson 21-03 wrote `nextSlot`; here you write its mirror image, `prevSlot`.

1. In `PrevSlot.lean`, write the body of `prevSlot`. It returns the slot one back from `cur`, or the last slot, number `cap - 1`, when `cur` is slot 0. Its result is a `Fin cap`, so each branch builds a pair: a number and a proof that the number is below `cap`. `hCap : 0 < cap` is there for the branch that needs it.
2. Prove the five locked evaluations `kills_middle`, `kills_wrap`, `kills_single`, `kills_first` and `kills_last`. Each says what your function returns for one real buffer, including a buffer with a single slot. If your definition is right, both sides compute to the same slot.

File: `chapters/21-invariants-in-types/exercises/03-ex1-the-previous-slot/PrevSlot.lean`

Done when: `./prove check 21-03-ex1` prints "goal met: pass".
