---
id: 10-05-ex2m
tier: core
minutes: 8
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Steps of four

Start at 3 and keep adding 4: `3, 7, 11, 15, …`. The first `n` of these numbers add up to `n * (2 * n + 1)`: `3 = 1 * 3`, `3 + 7 = 2 * 5`, `3 + 7 + 11 = 3 * 7`. The file defines `sumByFour` by recursion and proves, for you, lesson 10-05's sum of the first n numbers, `two_mul_sumTo`.

1. Read the worked proof of `two_mul_sumTo`. Put the cursor at the end of its `simp only` line and read what is left for `omega`.
2. Prove `sumByFour_eq : sumByFour n = n * (2 * n + 1)`. Start from a copy of the worked proof and change what the new definition and the new right-hand side need.
3. If `omega` fails, read its report: which atom in its `where` lines is a product that nothing else in the step mentions? Make the hypothesis and the goal speak the same atoms, and run `omega` again.
4. Before you move on, write in `chapters/10-automation/NOTES.md`, at the end of the section "10-05", why the step holds, in one sentence of algebra, without the word `omega`.

File: `chapters/10-automation/exercises/05-ex2m-steps-of-four/SumByFour.lean`

Done when: `./prove check 10-05-ex2m` prints "goal met: pass".
