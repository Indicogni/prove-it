---
id: 41-mx
tier: mixed
minutes: 12
lesson: 41-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Even halves

A packing tool splits even quantities into two equal halves. `EvenNat` holds a number together with a proof that the number is even, and `half` divides the number by 2. Two even quantities are compared as values of `EvenNat`, number and proof together.

1. Prove `even_ext`: two even quantities with the same number are equal. Take both apart; once the numbers are known to be the same, ask what is left to compare.
2. Prove `half_injective`: two even quantities with the same half are equal. An odd number would break this (5 and 4 have the same half under `/`), so the proof must use that both numbers are even. You may add lemmas of your own in the `helpers` region.

Every proof here must avoid `Classical.choice`.

The statements read the number inside a value as `x.val`; in your own lines, `x.val` and `x.1` both work.

File: `chapters/41-under-the-hood/exercises/mx-even-halves/EvenHalves.lean`

Done when: `./prove check 41-mx` prints "goal met: pass".
