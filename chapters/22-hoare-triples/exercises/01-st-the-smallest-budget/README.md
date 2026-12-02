---
id: 22-01-st
tier: read-state
minutes: 6
lesson: 22-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The smallest budget

`SmallestBudget.lean` holds the chapter's payment program `charge` and its search `search`, with three `#eval` lines to read. Lesson 22-01 ran both programs on other inputs; here you read new runs yourself.

1. Open `chapters/22-hoare-triples/exercises/01-st-the-smallest-budget/SmallestBudget.lean` in the editor. Put the cursor at the end of each `#eval` line and read the Infoview.
2. In `ANSWERS.toml` beside it, answer three questions, each with a number. Under `fee_mid`: the fee, in cents, that `charge` leaves for a payment of 17000 cents. Under `index_23`: the value of `i` when `search` stops on the key 23 in `batch`, started from `find23`, a state with leftover values. Under `budget_23`: the smallest budget with which `exec` finishes that search. The last `#eval` line runs it with the budgets 6, 7, 8 and 9, in that order.
3. Prove `small_three` at the end of the file: the payment of 2000 cents does not finish on a budget of 3 either. The program and the start state are closed, so Lean can run them inside the proof.
4. Delete the `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

Done when: `./prove check 22-01-st` prints "goal met: pass".
