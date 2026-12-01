---
id: 12-03-ex2m
tier: core
minutes: 8
lesson: 12-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A distance on Nat

On paper the distance between two numbers is |a − b|, and it satisfies the laws of a metric: the distance is 0 exactly when the two numbers are equal, it is symmetric, and going through a third number is never shorter (the triangle inequality). On `Nat`, `a - b` stops at 0 when `b` is larger, so the plain difference `gap a b := a - b` is not a distance. The starter also defines `dist a b := (a - b) + (b - a)`: at most one of the two truncated differences is not 0, and that one is the paper distance. Symmetry and `dist a a = 0` are proved for you.

1. Prove `gap_not_distance`: "gap is 0 only for equal numbers" is false. Find one pair where `gap` hits its junk value and the numbers differ.
2. Prove `dist_eq_zero`: distance 0 forces the two numbers to be equal.
3. Prove `dist_triangle`: `dist a c ≤ dist a b + dist b c`.

The worked proofs show the pattern: replace `dist` or `gap` by its body, then let `omega` settle the arithmetic, truncated subtractions included. The witness `dist_eq_zero_witness` is supplied: it applies `dist_eq_zero` at `a = b = 4`.

File: `chapters/12-honest-statements/exercises/03-ex2m-a-distance-on-nat/NatDistance.lean`

Done when: `./prove check 12-03-ex2m` prints "goal met: pass".
