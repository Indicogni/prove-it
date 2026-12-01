---
id: 11-04-ex1
tier: warm-up
minutes: 6
lesson: 11-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Finish the plan

`FinishPlan.lean` holds a top-down plan for "4 divides the product of four consecutive numbers", grouped as two pairs, the outer numbers and the inner ones: `n * (n + 3) * ((n + 1) * (n + 2))`. Each pair holds an even number, and two multiples of 2, multiplied, give a multiple of 4. The plan already checks: `four_dvd_mul_of_two` is proved for you, and the main theorem `four_dvd_prod4` is assembled from the lemmas. Two lemmas are still open.

1. Run `./prove check 11-04-ex1` and read which declarations depend on `sorry`. The main theorem is on the list, though its text holds no `sorry`.
2. Prove `two_dvd_outer_pair`: 2 divides `n * (n + 3)`. One of `n` and `n + 3` is even, because they differ by an odd number. Split on which factor is even, as `two_dvd_prod` does in `examples/SixDvd.lean`. Run the check again and see the list shrink.
3. Prove `two_dvd_inner_pair` the same way, for `n + 1` and `n + 2`.

The library facts you need are `Nat.dvd_mul_right_of_dvd` and `Nat.dvd_mul_left_of_dvd`; their `#check` cards are in lesson 11-04.

Repo path: `chapters/11-stuck/exercises/04-ex1-finish-the-plan/FinishPlan.lean`

Done when: `./prove check 11-04-ex1` prints "goal met: pass".
