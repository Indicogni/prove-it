---
id: 12-03-st
tier: read-state
minutes: 6
lesson: 12-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The empty average

A teammate tried to prove the average claim of lesson 12-03, "if every score is at least 5, the average is at least 5", at the one input none of their tests used: the empty list. The attempt is `chapters/12-honest-statements/demos/AverageEmptyAttempt.lean`. Read its proof state after the line `unfold averageOf`:

```sh
./prove goals chapters/12-honest-statements/demos/AverageEmptyAttempt.lean
```

In your editor, put the cursor at the end of the `unfold averageOf` line. Then answer three questions in `ANSWERS.toml`, each between the quotes:

1. `junk_division`: the right side of the goal computes to a division of two numbers once the sum and the length of the empty list are worked out. Write that division, as `a / b` with the two numbers.
2. `premise_can_fail`: can the hypothesis `h` be false here? Answer `yes` or `no`.
3. `guard`: which hypothesis about `xs` makes the general claim say what the teammate meant? Write its statement as it would follow the colon in a theorem's parentheses, in the style of `amt ≤ bal`.

File: `chapters/12-honest-statements/exercises/03-st-the-empty-average/ANSWERS.toml`

Done when: `./prove check 12-03-st` prints "goal met: every answer matches the protected answers (3 questions)".
