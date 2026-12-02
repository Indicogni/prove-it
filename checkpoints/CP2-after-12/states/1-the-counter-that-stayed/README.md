---
id: CP2-st1
tier: read-state
minutes: 10
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 1: the counter that stayed

A sensor log is a list of whole-degree readings. `countAbove xs` counts the readings above 100, one call per reading. A teammate also wrote `countGo n xs`, which walks the log once and carries the count so far in `n`, the way a loop variable would. Their claim: from any starting count `n`, the walk ends at `n` plus `countAbove xs`. They started a proof by induction on the log and stopped at a `sorry`. They now wonder whether the claim is false.

Read the attempt, `attempt/CountAttempt.lean`, one step at a time:

```sh
./prove goals checkpoints/CP2-after-12/states/1-the-counter-that-stayed/attempt/CountAttempt.lean
```

That prints the list of steps. To see the hypotheses and the goal before and after one step, add `:` and its line number, for example `…/CountAttempt.lean:31` for the `simp` in the first branch. In the editor, put the cursor at the end of each tactic line in turn instead. In each branch of the `cons` case, set `ih`, the induction hypothesis, beside the goal and ask which call of `countGo` each one is about.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `lost_at`: the line number of the tactic after which `ih` could only talk about one starting count, as the editor and `./prove goals` number the lines (digits only).
   - `stuck_branch`: the branch whose goal `ih` cannot reach. Write `above` (the reading is above 100) or `not-above`, in lower case.
   - `generalize`: the variable that `ih` must hold for every value of. Write its name.
2. Prove `countGo_eq` in `CountFix.lean`. The statement is locked; the moves are yours. The tactic policy is the CP2 policy: every tactic of chapters 00 to 12 on your path.

No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work.** Check this task on its own with `./prove check checkpoints/CP2-after-12/states/1-the-counter-that-stayed` (or `./prove check CP2-st1`). It grades `CountFix.lean` (no `sorry`, the standard axioms, the statement unchanged and the tactics within the CP2 policy) and compares `ANSWERS.toml` with the protected answers. After a pass, `solutions/checkpoints/CP2-after-12/states/1-the-counter-that-stayed/EXPLAIN.md` explains each answer and names the lessons to revisit.

Done when: the checkpoint check (`./prove check --checkpoint 2`, or the one-task command above) prints "goal met" for this task's two files, `CountFix.lean` and `ANSWERS.toml`.
