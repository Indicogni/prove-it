---
id: 34-05-ex2
tier: core
minutes: 8
lesson: 34-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hockey stick

Go down column `k` of Pascal's triangle from row 0 to row `n` and add the entries. The total is the entry one row further down and one column to the right. On the triangle the cells you add and the answer form a hockey stick: a long handle down the column and a short blade to the side. In column 1, for example, `0 + 1 + 2 + 3 = 6`, and 6 is `(4 : ℕ).choose 2`.

`hockey_stick` states it with the range form of the sum: `∑ i ∈ Finset.range (n + 1), i.choose k = (n + 1).choose (k + 1)`. The sum starts at row 0, while the figure I109b in lesson 34-05 draws the handle from row `k`: the rows above `k` contribute 0, since `i.choose k = 0` when `i < k` (`Nat.choose_eq_zero_of_lt`, 34-05). The lesson's pairs column, `examples/SecondColumn.lean`, is the case `k = 1` and the model for the proof.

What the checker requires: Mathlib has its own version, `Nat.sum_Icc_choose`, over an interval `Finset.Icc k n`; this file imports only a few modules, so that lemma does not exist here, and `./prove check` makes sure of it. `aesop`, `exact?`, `apply?` and `hint` are turned off. Delete the `-- GAP` marker when you are done.

File: `math/chapters/34-combinatorics/exercises/05-ex2-hockey-stick/HockeyStick.lean`

Done when: `./prove check 34-05-ex2` prints "goal met: pass".
