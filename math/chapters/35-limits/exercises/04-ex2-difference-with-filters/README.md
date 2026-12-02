---
id: 35-04-ex2
tier: core
minutes: 10
lesson: 35-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The difference law with filters

The lesson proved the sum law for Mathlib's `Tendsto` without naming a threshold. Prove the difference law the same way: `tendsto_sub'` (GAP `g1`) says that if `a` tends to `A` and `b` tends to `B`, then `a n - b n` tends to `A - B`.

The proof must use `filter_upwards`. Pass each "eventually" fact to it directly, as in `filter_upwards [ha (ε / 2) (half_pos hε), …] with n h₁ h₂`, rather than stating it first with `have`: the grader does not yet accept a `have` that states an eventually-fact, because it cannot read the `∀ᶠ` symbol in your lines, so pass each fact straight to `filter_upwards`. Mathlib's own laws for sums and differences, and the continuity route around `filter_upwards`, are refused here.

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`.

The second theorem, `tendsto_sub'_witness`, is supplied: it applies your theorem to two sequences that have limits, which shows that its hypotheses can hold together.

The file is `math/chapters/35-limits/exercises/04-ex2-difference-with-filters/DifferenceWithFilters.lean`.

Done when: `./prove check 35-04-ex2` prints "goal met: pass".
