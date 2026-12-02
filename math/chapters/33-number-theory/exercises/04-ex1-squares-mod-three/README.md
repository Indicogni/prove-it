---
id: 33-04-ex1
tier: warm-up
minutes: 5
lesson: 33-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Squares mod three

The file supplies a model, `sq_last_digit_ne_seven`: no square ends in 7. It is the last digit from lesson 33-04 in three lines. The first records that the remainder `n % 10` is below 10; the second asks `Nat.pow_mod` how the remainder of `n ^ 2` depends on the remainder of `n`; the third splits on the ten possible remainders with `interval_cases` and lets `omega` finish every case. Read it, then fill the GAP.

1. `sq_mod_three` (GAP `g1`): the square of every natural number leaves remainder 0 or 1 on division by 3. Copy the model and change what has to change: the divisor appears in each of the three lines.

In this chapter the checker does not yet accept `^` in lines you type; the statement already contains every power you need. When you need a power fact, let Lean state it, as the model's second line does: `have hp := Nat.pow_mod …` with no type after `hp`, then read it in the Infoview.

`exact?`, `apply?`, `hint` and `aesop` are turned off for this item.

The file is `math/chapters/33-number-theory/exercises/04-ex1-squares-mod-three/SquaresModThree.lean`.

Done when: `./prove check 33-04-ex1` prints "goal met: pass".
