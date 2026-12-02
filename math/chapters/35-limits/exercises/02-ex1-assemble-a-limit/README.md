---
id: 35-02-ex1
tier: warm-up
minutes: 5
lesson: 35-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Assemble a limit

The sequence `6, 5, 14/3, …` is `4` plus twice the reciprocal sequence: the term with index `n` is `4 + 2 * recip n`. Prove that it tends to `4`, with no new ε. Everything you need is supplied above the theorem, with its proof: the reciprocal sequence's limit from lesson 35-01, and the constant, sum and scalar laws from this lesson.

1. Open `AssembleALimit.lean` and read the four supplied theorems. Which one gives the `4`, which one the `2 * …`, and which one puts them together?
2. Prove `four_plus_tendsTo` in the gap. Build the limit from the laws, as the lesson's two assembled examples do. The laws hand back a limit in their own shape, which is not written `4`: close that gap too.
3. The proof must use `tendsTo_add` and `tendsTo_const_mul`. A fresh ε–N proof is refused, because the item practises assembling.

File: `math/chapters/35-limits/exercises/02-ex1-assemble-a-limit/AssembleALimit.lean`

Done when: `./prove check 35-02-ex1` prints "goal met: pass".
