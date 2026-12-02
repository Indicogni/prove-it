---
id: 20-05-st
tier: read-state
minutes: 8
lesson: 20-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The test that induction does not see

`okIn` counts the responses served without an error: the status codes below 400. A teammate stated the fold lemma for it for every starting count `acc` and generalized the accumulator, as lesson 20-05 does. But they wrote `induction cs` instead of `fun_induction okIn cs`, and Lean stopped them at `omega`. They now suspect the statement is false. Read the attempt, `chapters/20-programs-that-do-things/demos/OkFoldAttempt.lean`:

```sh
./prove goals chapters/20-programs-that-do-things/demos/OkFoldAttempt.lean
```

Or open it in the editor and put the cursor at the end of each tactic line in turn.

1. In `ANSWERS.toml`, next to this README, answer four questions. Under `ih_name`: right after the `induction` line, the name the `cons` case gives its induction hypothesis, exactly as printed. Under `broken_case`: the name of the case in which Lean reports an error, as the state after the `induction` line prints it after the word `case`. Under `goal_start`: in that case, after the `simp only` line, the starting count of the fold in the goal, exactly as printed. Under `ifs_after_rw`: after the `rw [ih]` line, how many `if … then … else` the goal holds (a number).
2. Prove `foldl_ok` in `chapters/20-programs-that-do-things/exercises/05-st-the-fixed-accumulator/OkCount.lean`. The statement is locked; the proof is yours.

Done when: `./prove check 20-05-st` prints "goal met: pass".
