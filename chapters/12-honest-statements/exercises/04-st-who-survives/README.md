---
id: 12-04-st
tier: read-state
minutes: 6
lesson: 12-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Who survives

`dropsSmaller` is a wrong version of `orderedInsert`: in the branch where `x` is larger than `y`, it forgets to keep `y`. A teammate tried to kill it twice, at the same input `(2, [1, 3])`: once with the statement `oneLonger` ("the result is one element longer") and once with `oneMoreX` ("the inserted value occurs once more"). The attempts are in `chapters/12-honest-statements/examples/KillAttempts.lean`, with anchors `a1` to `a3` and `b1` to `b4`. Read the proof state at each one: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/12-honest-statements/examples/KillAttempts.lean
```

Answer four questions in `ANSWERS.toml`, in this folder:

1. `closing_step`: in `kill_by_length`, give the anchor of the step that closes the goal `False`.
2. `h1_at_b3`: in `kill_by_count`, what is the type of `h1` right after the step at `b3`? Write it as the Infoview shows it.
3. `survives`: which of the two statements does `dropsSmaller` survive? Give its name.
4. `equivalent`: is `dropsSmaller` an equivalent mutant, that is, does it return the same list as `orderedInsert` on every sorted list? Answer `yes` or `no`.

File: `chapters/12-honest-statements/exercises/04-st-who-survives/ANSWERS.toml`

Done when: `./prove check 12-04-st` prints "goal met".
