---
id: 23-01-ex2m
tier: core
minutes: 8
lesson: 23-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Residues survive the wrap

`UInt64` addition is addition modulo `2 ^ 64`: the wrapped sum is the true sum, or the true sum minus `2 ^ 64`. Since 8 divides `2 ^ 64`, subtracting `2 ^ 64` does not change the remainder modulo 8. So the wrapped sum and the true sum leave the same remainder modulo 8, which is why the low three bits of a sum are right even after an overflow.

1. Prove `add_mod8`: fill the one GAP. Turn `(a + b).toNat` into an expression about natural numbers with `UInt64.toNat_add` (its `#check` card is in `demos/ToNatCards.lean`), then finish with `omega`, which handles `%` by a numeral. The grader checks that your proof uses `UInt64.toNat_add`, and refuses `grind` in this proof.
2. There is no witness: the statement has no hypotheses, so there is nothing to satisfy.

In ring terms: reduction from ℤ/2⁶⁴ℤ to ℤ/8ℤ is a ring map, because 8 divides 2⁶⁴. Modulo 9 the claim is false, since 9 does not divide `2 ^ 64`: the from-math note of lesson 23-01 evaluates `2 ^ 63 + 2 ^ 63` as words and `2 ^ 64` modulo 9, and the two remainders differ.

Repo path: `chapters/23-bits/exercises/01-ex2m-residues-survive-the-wrap/ResidueMod8.lean`

Done when: `./prove check 23-01-ex2m` prints "goal met: pass".
