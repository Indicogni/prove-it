---
id: 31-03-ex1
tier: warm-up
minutes: 5
lesson: 31-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pick the tool

The file supplies a model, `square_of_sum`: the square of a sum, multiplied out, proved by one tactic. Each of the four statements after it is closed by one tactic too, but not always the model's. Read the shape of each goal, pick the tool whose territory it is in (lesson 31-03 has the map), and fill the GAP.

1. `square_of_diff` (GAP `g1`): the model's statement with a minus sign.
2. `mean_le_upper` (GAP `g2`): the mean of `a` and `b` is at most `b`, given `a ≤ b`.
3. `sum_sq_add_one_pos` (GAP `g3`): two squares plus one is positive, for every `a` and `b`.
4. `tenths` (GAP `g4`): `0.1 + 0.2 = 0.3` in the real numbers.

If a tool fails, read its message before you try the next one: it tells you which part of the goal was outside its territory. Some goals are in more than one territory. The checker asks for the tool built for each goal's shape, and says so if another tool closed it.

The last theorem, `mean_le_upper_witness`, is supplied. It applies `mean_le_upper` at 0 and 1, to show that its hypothesis can hold; it passes once your proof does.

The file is `math/chapters/31-numbers-and-casts/exercises/03-ex1-pick-the-tool/Toolbox.lean`.

Done when: `./prove check 31-03-ex1` prints "goal met: pass".
