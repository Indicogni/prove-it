---
id: 23-05-ex1
tier: warm-up
minutes: 5
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hand it to the kernel

The payments check `canAfford` adds the price and the fee before it compares them with the balance. The theorem `big_price_passes` says that it approves an account with balance 0 for a price of `2 ^ 63` plus a fee of `2 ^ 63`. That is the bug, stated as a fact the kernel can check.

1. Try `decide` in the GAP first. Read the message: it is about where the evaluation ran, not about whether the claim is true.
2. Replace it with one tactic that leaves the evaluation to the kernel.
3. Run `./prove axioms` on the file and read the list.

The grader accepts exactly one tactic, and refuses `bv_decide` and `grind` here: this exercise is about `decide` and where it computes.

File: `chapters/23-bits/exercises/05-ex1-hand-it-to-the-kernel/KernelDecide.lean`

Done when: `./prove check 23-05-ex1` prints "goal met: pass".
