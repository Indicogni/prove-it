---
id: 36-00-ex1
tier: warm-up
minutes: 5
lesson: 36-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Complete the table

The square's eight moves, as in the lesson: `r0`, `r1`, `r2`, `r3` turn it by 0, 1, 2 or 3 quarter turns counterclockwise; `s0` flips it across the horizontal axis, and `sk` is "first `rk`, then `s0`". A product `a * b` means "first `b`, then `a`".

The lesson's table of all products has four cells left empty. Fill them, with your paper square, with the four product rules of the lesson, or both. Then write each answer in `ANSWERS.toml`, next to this README, between the quotes, as a move's name such as `r2` or `s1`.

1. `r2_times_s1`: the move `r2 * s1`.
2. `s0_times_s2`: the move `s0 * s2`.
3. `s2_times_s1`: the move `s2 * s1`. Do `s1` first.
4. `s3_times_r1`: the move `s3 * r1`. Do `r1` first.

The file is `math/chapters/36-structures-and-blueprints/exercises/00-ex1-complete-the-table/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 36-00-ex1` prints "goal met: every answer matches the protected answers".
