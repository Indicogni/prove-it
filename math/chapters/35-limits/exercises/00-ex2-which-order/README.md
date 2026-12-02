---
id: 35-00-ex2
tier: core
minutes: 8
lesson: 35-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which order?

Two sentences use the same words in a different order. Read each as a game, as in the lesson: whoever says "for every" lets the sceptic choose; whoever says "there is" chooses, knowing only what was chosen before.

- **Tolerance first:** for every ε > 0 there is an index N such that every term from index N on is within ε of L.
- **Threshold first:** there is an index N such that, for every ε > 0, every term from index N on is within ε of L.

For each question, decide on paper, then write your answer in `ANSWERS.toml`, next to this README, between the quotes.

1. `recip_epsilon_first`: does the tolerance-first sentence hold for the reciprocal sequence 1, 1/2, 1/3, … and L = 0? Write `yes` or `no`.
2. `recip_n_first`: does the threshold-first sentence hold for the reciprocal sequence and L = 0? Write `yes` or `no`.
3. `constant_n_first`: does the threshold-first sentence hold for the constant sequence 5, 5, 5, … and L = 5? Write `yes` or `no`.
4. `alt_limit`: a number L for which the alternating sequence 1, −1, 1, −1, … satisfies the tolerance-first sentence. Write the number, or `none` if there is no such number.
5. `climb_lub`: the least upper bound of the climbing sequence 0, 1/2, 2/3, 3/4, …. Write the number.

The file is `math/chapters/35-limits/exercises/00-ex2-which-order/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 35-00-ex2` prints "goal met".
