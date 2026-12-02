<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 35-05-ex1 · Model answer

The proof takes the tolerance with `intro ε hε` and answers with the window `ε / 3`, which `positivity` shows is positive. After `intro y hy`, `change` restates the goal without the `fun`, and `ring` rewrites the difference `3 * y + 1 - (3 * x + 1)` as `3 * (y - x)`. `abs_mul` splits the absolute value into `|3| * |y - x|`, `abs_of_pos` turns `|3|` into `3`, and `linarith` finishes from `hy : |y - x| < ε / 3`. The window does not mention `x`: one `δ` serves every point, so the same proof shows the line is uniformly continuous, unlike the square function in `examples/NotUniform.lean`.
