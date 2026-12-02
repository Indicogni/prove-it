---
id: 22-03-ex2m
tier: core
minutes: 8
lesson: 22-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Triangular numbers

The triangular number `1 + 2 + … + n` has the closed form `n * (n + 1) / 2`, which Gauss is said to have found as a schoolboy. Here a loop computes it one term at a time: `i := 0; t := 0; while i < n do (i := i + 1; t := t + i)`. To stay in `Nat` without division, the statement doubles it: `2 * t = n * (n + 1)`.

1. Prove `triangle_closed` in GAP `g1`.
2. You choose the invariant. It must say what `t` is after `i` passes, and it must also say that `i` never runs past `n`: without that, the exit tells you only `i ≥ n`.
3. The program is an assignment followed by a loop: cut it with `seq_rule`, the invariant as the middle condition, then use `triple_of_wp` for the first half and `loop_rule` for the second. In the first half, read the goal after `simp only [wp]`: the state after `i := 0; t := 0` makes your invariant a claim about zeros, and `simp` finishes it (the odd-squares example of lesson 22-03 does the same). The step multiplies two variables, so `omega` cannot finish it; `grind` can.

The file is `chapters/22-hoare-triples/exercises/03-ex2m-triangular-numbers/Triangular.lean`.

Done when: `./prove check 22-03-ex2m` prints "goal met: pass".
