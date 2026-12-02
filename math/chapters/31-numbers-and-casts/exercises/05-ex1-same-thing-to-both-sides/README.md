---
id: 31-05-ex1
tier: warm-up
minutes: 5
lesson: 31-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The same thing to both sides

The file supplies two models. `add_both` adds `c` to both sides of `a ≤ b` with `gcongr`. `x_eq_three` gets `x = 3` from `x + y = 5` and `x - y = 1` with `linear_combination`. Four statements follow, each a small change of one model.

1. `mul_both` (`g1`) multiplies both sides of `a ≤ b` by `c`. Before you write anything, say what `gcongr` will need to know about `c`, and find it among the hypotheses.
2. `square_both` (`g2`) squares both sides of `x ≤ y`. Same move; same question about what it needs.
3. `y_eq_two` (`g3`) gets `y = 2` from the same two equations. Work out on paper which combination of `h1` and `h2` gives `y = 2`, then write it the way the model does.
4. `sq_sub_sq_of_sub_eq_one` (`g4`) has one hypothesis, `h : a - b = 1`. The coefficient you multiply `h` by does not have to be a number: it can be an expression in `a` and `b`. Find it on paper first: what times `a - b` is `a ^ 2 - b ^ 2`?

If `linear_combination` fails, read the goal in its message: it is what is left after your combination, and it tells you how far off the coefficients are.

Each GAP must use its model's tactic, because this item practises them: the checker asks for `gcongr` in `g1` and `g2` and for `linear_combination` in `g3` and `g4`. Squares in the statements use `^`; your own proof lines cannot write `^` yet (statements may use it), so write a square as `x * x` or pass `sq_nonneg (…)` as a term if you need one.

The file is `math/chapters/31-numbers-and-casts/exercises/05-ex1-same-thing-to-both-sides/BothSides.lean`.

Done when: `./prove check 31-05-ex1` prints "goal met: pass".
