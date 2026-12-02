---
id: 32-05-ex1
tier: warm-up
minutes: 5
lesson: 32-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Same hour

A log service groups timestamps, counted in seconds, into one bucket per hour: `sameHour a b` says that some hour `h` holds both, that is `a / 3600 = h` and `b / 3600 = h`, where `/` on natural numbers is integer division. The file supplies a model, `sameRem_equiv`: having the same remainder modulo `n` is an equivalence, proved by one anonymous constructor with three functions in it. Read it, then fill the two GAPs.

1. `sameHour_equiv` (GAP `g1`): falling in the same hour is an equivalence. The model's term does not fit as it stands: `sameHour` is an `∃` with an "and" inside, not an equation, so `rfl`, `symm` and `trans` have nothing to act on. Keep the model's plan, one proof per field, and adapt each field. Reflexive names an hour. Symmetric takes the hour apart and swaps its two facts. Transitive takes two hours apart and shows that the first hour also holds the third timestamp. You may start with `constructor`, as the minute buckets do in the lesson.
2. `sameHour_example` (GAP `g2`): 3600 and 7199 fall in the same hour, and 3599 and 3600 do not. For the first half, name the hour. For the second, `decide` meets the problem from the lesson in a new place: it needs an algorithm for the statement as Lean sees it, and an `∃` over every natural number has none. Take the hour apart instead, and let `omega` compare the two facts.

`aesop`, `simp`, `simp_all`, `norm_num`, `exact?`, `apply?` and `hint` are turned off for this item, so that you read the definition yourself.

The file is `math/chapters/32-sets-and-functions/exercises/05-ex1-same-hour/SameHour.lean`.

Done when: `./prove check 32-05-ex1` prints "goal met: pass".
