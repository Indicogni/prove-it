---
id: 36-00-ex2
tier: core
minutes: 9
lesson: 36-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Group or not?

Six candidates, each a set with an operation. For each one, check closure and the three laws of the lesson in this order, and stop at the first that fails:

1. **closure**: the product of any two elements of the set is in the set;
2. **associativity**: `(a * b) * c = a * (b * c)` for all `a`, `b`, `c` in the set;
3. **identity**: some element `e` of the set has `e * a = a` and `a * e = a` for every `a`;
4. **inverse**: for every `a` there is a `b` in the set with `b * a = e` and `a * b = e`.

Write `group` if all four checks pass, or the name of the first one that fails: `closure`, `associativity`, `identity` or `inverse`. Answers go in `ANSWERS.toml`, next to this README, between the quotes.

1. `a_mod5`: the set {1, 2, 3, 4} under multiplication modulo 5 (multiply, keep the remainder after dividing by 5).
2. `b_mod5_with_zero`: the set {0, 1, 2, 3, 4} under multiplication modulo 5.
3. `c_two_rotations`: the square's moves {`r0`, `r1`} under `*`, "first the right one, then the left one".
4. `d_four_moves`: the square's moves {`r0`, `r2`, `s0`, `s2`} under the same `*`.
5. `e_subtraction`: all the integers …, −2, −1, 0, 1, 2, … under subtraction, `a * b = a − b`.
6. `f_even_products`: the even integers …, −4, −2, 0, 2, 4, … under ordinary multiplication.

You may take as known that multiplying remainders, multiplying integers and composing moves are associative operations. Subtraction you check yourself.

The file is `math/chapters/36-structures-and-blueprints/exercises/00-ex2-group-or-not/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 36-00-ex2` prints "goal met: every answer matches the protected answers".
