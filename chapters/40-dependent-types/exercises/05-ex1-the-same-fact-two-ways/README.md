---
id: 40-05-ex1
tier: warm-up
minutes: 6
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The same fact, three ways

"Appending the empty batch on the right changes nothing", in three designs for a batch of exactly `n` values. The statements are supplied and locked; each proof is yours, from a blank line.

1. `VecS.append_nil`, the subtype design: a list with a proof of its length. Here `append` adds the lengths as `n + m`, so the two sides have one type. A value of `VecS α n` is a pair; take it apart first.
2. `Vec.toList_append_nil`, the vector design. The equation between vectors would compare `Vec α (0 + n)` with `Vec α n` (lesson 40-04), so the statement compares the lists underneath.
3. `list_append_nil`, a plain list: no length in the type at all.

Before you start, predict which of the three proofs will be longest, and why.

File: `chapters/40-dependent-types/exercises/05-ex1-the-same-fact-two-ways/EmptyOnTheRight.lean`

Done when: `./prove check 40-05-ex1` prints "goal met: pass".
