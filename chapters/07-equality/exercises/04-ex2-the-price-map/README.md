---
id: 07-04-ex2
tier: core
minutes: 8
lesson: 07-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The price map

A pricing step applies `fun p => 0 + 1 * p` to every price in a list: it multiplies each price by one, on the left, and adds a zero discount in front. Show that the list comes out as it went in.

Neither `rw [Nat.zero_add]` nor `rw [Nat.one_mul]` reaches the arithmetic on the whole goal: it sits behind `fun p =>`. So the proof goes in two steps, and the `have` line that states the first one is supplied.

1. Gap `g1`: prove `hf`, the equation between the two functions themselves. Two library equations are needed once the input has a name; read the goal after each one.
2. Gap `g2`: rewrite the goal with `hf`. The whole function `fun p => 0 + 1 * p` mentions no bound name from outside itself, so `rw` can match it.

The file is `chapters/07-equality/exercises/04-ex2-the-price-map/PriceMap.lean`. The check asks for `funext` in this proof. A math variant of the same skill is `07-04-ex2m`; do either.

Done when: `./prove check 07-04-ex2` prints "goal met: pass".
