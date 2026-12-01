---
id: 08-04-st
tier: read-state
minutes: 6
lesson: 08-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The early intro

A teammate stated the running-total loop with the accumulator after the colon: `∀ acc : Nat, sumLoop n acc = sumTo n + acc`. They took the accumulator with `intro acc`, then ran `induction n`, and got stuck in the step case. They now suspect the statement is false. Read the attempt, `chapters/08-induction/demos/EarlyIntroAttempt.lean`:

```sh
./prove goals chapters/08-induction/demos/EarlyIntroAttempt.lean
```

Or open it in the editor and put the cursor at the end of each tactic line in turn. Compare `ih` with the goal in the `succ` case.

1. In `ANSWERS.toml`, next to this README, answer the two questions: the tactic line after which `ih` could only talk about one accumulator (copy the tactic, without the comment after it), and whether the statement is true (write `yes` or `no`, in lower case).
2. Prove `sumLoop_eq_all` in `EarlyIntro.lean`. The statement is locked; the order of the moves is yours.

Repo path: `chapters/08-induction/exercises/04-st-the-early-intro/`

Done when: `./prove check 08-04-st` prints "goal met: pass".
