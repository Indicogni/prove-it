---
id: 35-03-ex3
tier: stretch
minutes: 15
lesson: 35-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A convergent sequence is Cauchy

A sequence is a *Cauchy sequence* when its terms end up close to each other: for every tolerance `ε > 0` there is an index from which any two terms are within `ε` of each other. The definition never mentions a limit, which is why it is useful: you can check it on a sequence whose limit you do not know.

This Stretch proves one direction: a sequence with a limit is Cauchy. The other direction, that every Cauchy sequence of reals has a limit, is also true, but it needs the completeness of ℝ, the least-upper-bound property (lesson 35-00 introduces it, if your path took that lesson). It fails over the rationals, and it is not proved here.

1. Open `math/chapters/35-limits/exercises/03-ex3-convergent-is-cauchy/ConvergentIsCauchy.lean`.
2. The statement `cauchy_of_tendsTo h` has three quantifiers before the inequality, plus one more index: `∀ ε > 0, ∃ N, ∀ m ≥ N, ∀ n ≥ N, |a m - a n| < ε`. Introduce `ε` first and choose `N` before you meet `m` and `n`.
3. Two terms near `L` are near each other: the distance from `a m` to `a n` is at most the distance from `a m` to `L` plus the distance from `L` to `a n`. Ask `h` for a tolerance small enough that the two pieces add up to less than `ε`.
4. Replace the `sorry -- GAP` line with your proof and delete the `-- GAP` marker.

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`. The grader refuses `Filter.Tendsto`, `CauchySeq` and the best-known lemmas of Mathlib's limit library here; do the split by hand.

Done when: `./prove check 35-03-ex3` prints "goal met: pass".
