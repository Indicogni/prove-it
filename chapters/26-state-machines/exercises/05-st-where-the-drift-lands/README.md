---
id: 26-05-st
tier: read-state
minutes: 6
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the drift lands

An agent's reply proved `handle_monotone` with one hypothesis more than the contract's, and its file builds. `chapters/26-state-machines/demos/EditedStatement.lean` holds the agent's handler and theorem, and below them `two_writes`, a theorem a teammate wrote against the contract. Run it and read every line of the output:

```sh
./prove check chapters/26-state-machines/demos/EditedStatement.lean
```

Or open the file in the editor and put the cursor on the line Lean underlines.

1. In `ANSWERS.toml`, next to this README, answer the two questions: how many explicit arguments the agent's `handle_monotone` takes, and the type that Lean expected in the second error of the output.
2. In `DriftFix.lean`, prove `handle_monotone` with the contract's statement: no extra hypothesis. The statement is locked, and so is `two_writes` below it, which must build against your theorem. The handler's `if` already checks the fence; look at what `h` tells you in each branch.

Repo path: `chapters/26-state-machines/exercises/05-st-where-the-drift-lands/`

Done when: `./prove check 26-05-st` prints "goal met: pass".
