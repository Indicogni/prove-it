---
id: 41-00-ex1
tier: warm-up
minutes: 6
lesson: 41-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Last-digit buckets

Group natural numbers by their last decimal digit: 13 and 23 share a bucket, 13 and 14 do not. `LastDigit.lean` supplies the relation `sameLast a b`, which says `a % 10 = b % 10`. The statements are written; both proofs are yours.

1. `sameLast_equiv`: "same last digit" is reflexive, symmetric and transitive. `constructor` opens one goal per law, as the lesson's `minuteSetoid` packed three laws into one pair. Each law is a fact about equations, once you look through `sameLast`.
2. After it, the file packs the relation and your proof into the setoid `lastSetoid`.
3. `class_13_23`: 13 and 23 have the same class. Ask only for what an equation of classes needs, then restate the goal as remainders before you compute.

File: `chapters/41-under-the-hood/exercises/00-ex1-last-digit-buckets/LastDigit.lean`

Done when: `./prove check 41-00-ex1` prints "goal met: pass".
