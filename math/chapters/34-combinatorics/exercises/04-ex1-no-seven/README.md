---
id: 34-04-ex1
tier: warm-up
minutes: 5
lesson: 34-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# No seven

Somebody says they have drawn a finite graph whose degrees add up to 7. Before you write anything, decide why that cannot happen: what does every edge add to the sum of the degrees?

`degree_sum_ne_seven` states it for every finite simple graph `G` on a type `V`: `∑ v, G.degree v ≠ 7`. The symbol `≠` is read "is not equal to"; a proof of `a ≠ b` is a proof that `a = b` leads to a contradiction, and `omega` handles it like any other linear fact about natural numbers.

1. Turn the sum of the degrees into a count of edges with Mathlib's handshake lemma, `SimpleGraph.sum_degrees_eq_twice_card_edges` (its `#check` card is in `demos/CountingLemmas.lean`). You can write it as `G.sum_degrees_eq_twice_card_edges`, because `G` is its first explicit argument.
2. Look at the goal. It is now about one unknown number, the number of edges. Which tactic proves that twice a natural number is never 7?

Delete the `-- GAP` marker when you are done. `aesop`, `exact?`, `apply?` and `hint` are turned off here: the exercise is the rewrite.

File: `math/chapters/34-combinatorics/exercises/04-ex1-no-seven/DegreeParity.lean`

Done when: `./prove check 34-04-ex1` prints "goal met: pass".
