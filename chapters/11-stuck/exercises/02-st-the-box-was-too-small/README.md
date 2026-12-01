---
id: 11-02-st
tier: read-state
minutes: 8
lesson: 11-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The box was too small

A teammate claims that `n * n < 3 * n + 10` for every natural number `n`. Before trying a proof, they checked the claim with `decide` in boxes of three sizes, then evaluated both sides at one input. Their file is `chapters/11-stuck/demos/BoxMissed.lean`. Each check that failed sits under `#guard_msgs`, and the docstring above it is Lean's message, copied by the course from a real run. Open the file and read the four results in order, as lesson 11-02 reads them. Then write four answers in `ANSWERS.toml`. The checker compares each answer with the protected one, ignoring extra spaces; case counts.

1. `named_input`: the check of the box `n < 10` failed. Which input does its message name? Write the number, or `none` in lowercase.
2. `first_failing_input`: the smallest `n` for which the claim is false. Write the number.
3. `largest_passing_bound`: the largest bound `B` for which `∀ n < B, n * n < 3 * n + 10` passes by `decide`. Write the number.
4. `above_the_box`: what does the passing check below 5, on its own, tell you about `n = 100`? Write the capital letter of your choice.

The choices for question 4:

- A: the claim holds at 100.
- B: the claim fails at 100.
- C: nothing; 100 is outside the box it checked.

Repo path: `chapters/11-stuck/exercises/02-st-the-box-was-too-small/ANSWERS.toml`

Done when: `./prove check 11-02-st` prints "goal met".
