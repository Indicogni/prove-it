---
id: rep-13
tier: rep
minutes: 10
lesson: 34-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-13: Finset sums

This rep is in the math package: it needs Mathlib (`cd math && lake exe cache get`, once, lesson 30-01).

**The skill.** A sum `∑ i ∈ range n, f i` (read "the sum of `f i` for `i` from 0 to `n - 1`", typed `\sum` and `\in`) is taken apart with a few library lemmas (lesson 34-02): `Finset.sum_range_succ` splits off the last term, which is the step of an induction on `n`; `Finset.sum_add_distrib` splits the sum of a sum; `Finset.mul_sum` moves a constant factor in or out. After the rewrite, the rest is algebra for `ring`. On paper: "split off the last term, use the induction hypothesis, and simplify".

**The task.** `SquareRows.lean` has two theorems. Prove `sum_odd_rows` by induction on `n` (the grader requires `induction`), and `sum_two_counts` by rewriting with the two lemmas its GAP comment describes. Names of library lemmas are allowed here; finding them is part of the rep. Before each `rw`, write down the shape you expect the goal to take.

File: `math/drills/reps/13-finset-sums/SquareRows.lean`

Done when: `./prove check rep-13` prints "goal met: pass".
