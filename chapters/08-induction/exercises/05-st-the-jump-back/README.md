---
id: 08-05-st
tier: read-state
minutes: 6
lesson: 08-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The jump back

`thirds n` counts how many full groups of three fit in `n`; for `n + 3` it calls itself on `n`, three back. A teammate proves `le_thirds`, `n ≤ 3 * thirds n + 2` (at most two are left over), by plain induction on `n`, and `omega` refuses the step case. Their attempt is `chapters/08-induction/demos/ThirdsStuck.lean`. Run it and read `omega`'s message, or put the cursor at the end of each line of the step case:

```sh
./prove check chapters/08-induction/demos/ThirdsStuck.lean
```

`omega` lists the terms it could not look inside as letters, with a `where` table that says which term each letter stands for.

1. In `ANSWERS.toml`, in this folder, write the letter that stands for the `thirds` term the induction hypothesis `ih` talks about (`hypothesis_letter`), and the letter that stands for the `thirds` term the goal of the step case needs a fact about (`goal_letter`). Write the letter only, as the `where` table prints it.
2. In `JumpBack.lean`, prove `le_thirds` with an induction whose hypothesis is about the number that `thirds` calls itself on.

The files are `chapters/08-induction/exercises/05-st-the-jump-back/ANSWERS.toml` and `chapters/08-induction/exercises/05-st-the-jump-back/JumpBack.lean`.

Done when: `./prove check 08-05-st` prints "goal met: pass".
