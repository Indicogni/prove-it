---
id: 12-01-st
tier: read-state
minutes: 6
lesson: 12-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where it got stuck

A teammate tried to prove that `zeroSort` sorts every list, and stopped at a `sorry`. The attempt is `chapters/12-honest-statements/examples/ZeroSortStuck.lean`. Its steps carry anchors `t1` to `t6`. Read the proof state at each one: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/12-honest-statements/examples/ZeroSortStuck.lean
```

`refine ⟨?_, ?_, ?_⟩` (anchor `t2`) splits `SortsTo` into its three clauses, one goal each, and each `·` bullet works on one of them.

Answer two questions in `ANSWERS.toml`, in this folder:

1. `false_goal_step`: one of the three goals is false for some list `xs`, so no step could ever close it. Give the anchor of the first step that works on that goal.
2. `failing_x`: in that goal, take `xs = [3]`. Give the value of `x` for which the hypothesis `hx` holds and the equation in the goal is false.

File: `chapters/12-honest-statements/exercises/01-st-where-it-got-stuck/ANSWERS.toml`

Done when: `./prove check 12-01-st` prints "goal met".
