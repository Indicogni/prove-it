---
id: rep-15
tier: rep
minutes: 15
lesson: 35-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-15: the ε–N template

This rep is in the math package: it needs Mathlib (`cd math && lake exe cache get`, once, lesson 30-01).

**The skill.** Every proof that a sequence tends to a limit from the definition has the same four moves (lesson 35-01): take a tolerance `ε > 0`; choose a threshold `N` from `ε` (here a whole number above `5 / ε`, which `exists_nat_gt` provides); take an index `n ≥ N`; show the distance `|a n - L|` is below `ε`. The choice of `N` is the mathematics; the rest is bookkeeping with inequalities. On paper you would find `N` by solving `5 / (n + 1) < ε` for `n`.

**The task.** Prove `cools_to_room` in `CoolingCup.lean` from the definition `TendsTo` at the top of the file. Mathlib's own limit library (`Filter.Tendsto` and its lemmas) is refused here: the threshold is the point of the rep. Write the threshold on paper first, then the four moves. The bookkeeping takes four library facts, allowed by name: `exact_mod_cast hn` turns `N ≤ n` into `(N : ℝ) ≤ n`; `abs_of_pos` removes the absolute value of a positive number; `div_lt_iff₀ hpos` turns `5 / (n + 1) < ε` into `5 < ε * (n + 1)` when `hpos : 0 < n + 1` (use it on the threshold `hN` too); and `nlinarith` closes the product that is left.

File: `math/drills/reps/15-epsilon-n/CoolingCup.lean`

Done when: `./prove check rep-15` prints "goal met: pass".
