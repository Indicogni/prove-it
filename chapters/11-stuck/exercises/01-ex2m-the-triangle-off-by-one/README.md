---
id: 11-01-ex2m
tier: core
minutes: 8
lesson: 11-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The triangle off by one

The `n`-th triangular number is `1 + 2 + ⋯ + n`, the number of dots in a triangle with `n` rows. A classmate defined it by recursion as `fun | 0 => 0 | n + 1 => tri n + n` (the comment above GAP `s1` quotes it), and the claim `le_tri`, `n ≤ tri n` ("`n` is at most `tri n`"), will not prove. `tri_zero` and `tri_succ` state the two equations that define the triangular numbers. All three statements are locked.

1. In GAP `s1`, replace `sorry` with the classmate's definition, keeping the `fun` form with one case per line, as in the comment.
2. In GAP `g1`, prove `le_tri` by induction on `n`, as in lesson 08-01: `induction n with`, `decide` for `zero`, and in the `succ k ih` case restate the goal with `show k + 1 ≤ tri k + k` before `omega`.
3. Run `./prove check 11-01-ex2m`. Read the stuck goal and its hypothesis `ih`. Is the claim false for the classmate's `tri`? Try `n = 1` by hand: how many dots does a triangle with one row have?
4. Decide which kind of stuck this is, and fix what is wrong in GAP `s1`. Then update the `show` line of your proof to match your definition, and prove `tri_zero` and `tri_succ` (both sides compute to the same term).

File: `chapters/11-stuck/exercises/01-ex2m-the-triangle-off-by-one/TriangleOffByOne.lean`

Done when: `./prove check 11-01-ex2m` prints "goal met: pass".
