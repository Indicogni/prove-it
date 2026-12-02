---
id: 25-01-st
tier: read-state
minutes: 6
lesson: 25-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The glued squares

`view_run` in `chapters/25-refinement/examples/LogStoreSquare.lean` says that running any list of operations on the log, then viewing, gives the same model as viewing, then running the operations on the model. Its proof has anchors `r1` (the `induction` line), `r0` (the `rfl` of the empty case), `r2`, `r3` and `r4`. Read the proof state at them: open the file and put the cursor on each line, or find a line with `grep -n '@at r3' chapters/25-refinement/examples/LogStoreSquare.lean` and run

```sh
./prove goals chapters/25-refinement/examples/LogStoreSquare.lean:<line>
```

which prints the goal before and after that line.

Answer four questions in `ANSWERS.toml`, in this folder:

1. `goals_after_r1`: how many goals are open right after `induction ops generalizing s`? Write a number.
2. `nil_right`: in the goal for the empty list, before `r0`, what is the right side of the equation? Write it as the Infoview shows it.
3. `ih_binds`: in the goal for a nonempty list, `ih` begins with `∀ (… : LogStore)`. Which name does it bind?
4. `left_after_r3`: after the step at `r3`, the left side of the goal is a run of the rest of the operations on the model, from some model state. Which one? Write it as the Infoview shows it.

File: `chapters/25-refinement/exercises/01-st-the-glued-squares/ANSWERS.toml`

Done when: `./prove check 25-01-st` prints "goal met".
