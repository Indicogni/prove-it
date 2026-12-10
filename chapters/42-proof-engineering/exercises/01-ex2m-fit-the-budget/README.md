---
id: 42-01-ex2m
tier: core
minutes: 8
lesson: 42-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fit the budget

The file defines the triangular numbers, `tri n = 0 + 1 + ⋯ + n`, with the two lemmas `tri_zero` and `tri_succ`, and states two closed claims:

- `tri_add_le_below_30`: for all `m` and `n` below 30, `tri m + tri n ≤ tri (m + n)`;
- `tri_1000`: `tri 1000 = 500500`.

The grader checks this file under a heartbeat budget far below Lean's default (heartbeats are Lean's count of its own work, lesson 11-06). With Lean's default budget, `decide` proves the first claim by checking every pair; under this budget it runs out. For the second claim, `decide` stops at Lean's recursion limit, a separate limit from heartbeats (`demos/DecideBudget.lean` pins that message). `decide +kernel` is refused here: it skips the elaborator and asks the kernel to evaluate the claim, and the kernel keeps its own count of work, which this budget item does not measure (lesson 42-01, `demos/KernelOwnBudget.lean`).

1. In the `helpers` region, state and prove the lemmas you need, each one for every number. Two facts do the work. The triangle of a sum is the two triangles plus a rectangle: `tri (m + n) = tri m + tri n + m * n`. Gauss's formula, doubled so that no division appears: `2 * tri n = n * (n + 1)`. Prove each by induction.
2. Prove the two claims from your lemmas. Each needs your lemma once and a step of linear arithmetic.

The budget applies to every declaration in the file, yours included; a proof by induction with `simp only` and `omega` fits with room to spare. This item refuses `set_option` in your regions, as a gate does.

The arithmetic lemmas you may name are the ones taught by lesson 07-05: `Nat.add_zero`, `Nat.zero_add`, `Nat.add_comm`, `Nat.add_assoc`, `Nat.mul_comm`, `Nat.mul_assoc`, `Nat.mul_one`, `Nat.one_mul`, `Nat.mul_zero`, `Nat.zero_mul`, `Nat.mul_add`, `Nat.add_mul` and `Nat.two_mul`, besides `tri_zero` and `tri_succ` in the file. A name outside that list, such as `Nat.mul_succ`, is refused by the check even when Lean accepts it.

File: `chapters/42-proof-engineering/exercises/01-ex2m-fit-the-budget/FitTheBudget.lean`

Done when: `./prove check 42-01-ex2m` prints "goal met: pass".
