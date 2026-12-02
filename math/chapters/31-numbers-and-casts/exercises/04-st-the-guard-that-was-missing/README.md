---
id: 31-04-st
tier: read-state
minutes: 8
lesson: 31-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The guard that was missing

A teammate tried two proofs and got two failures. Print each report from the repository root:

```sh
./prove check math/chapters/31-numbers-and-casts/demos/FieldSimpNeedsGuard.lean
./prove check math/chapters/31-numbers-and-casts/demos/NlinarithNeedsAHint.lean
```

The first report is about `div_self_unguarded`, which asks for `x / x = 1` for every real `x`. The second is about `two_mul_le_unhinted`, which asks for `2 * a * b ≤ a ^ 2 + b ^ 2`. Read each report line by line, as lesson 31-04 reads them, then write four answers in `ANSWERS.toml`. Copy goals from the reports where you can.

1. `goal_left`: after the tactic gave up on `div_self_unguarded`, what goal was left? Write the part after `⊢`.
2. `lhs_at_zero`: what is the value of `x / x` in Lean at `x = 0`? Write a number.
3. `negated_goal`: in the second report, which hypothesis did the tactic add before it searched for a contradiction? Write its statement, the part after the colon.
4. `hint`: which fact, given as a hint, makes the second proof go through? Write one letter.

The facts for question 4:

- A: `sq_nonneg (a - b)`, which says `0 ≤ (a - b) ^ 2`.
- B: `sq_nonneg (a + b)`, which says `0 ≤ (a + b) ^ 2`.
- C: `mul_pos`, which says that the product of two positive numbers is positive.

Repo path: `math/chapters/31-numbers-and-casts/exercises/04-st-the-guard-that-was-missing/ANSWERS.toml`

Done when: `./prove check 31-04-st` prints "goal met: every answer matches the protected answers".
