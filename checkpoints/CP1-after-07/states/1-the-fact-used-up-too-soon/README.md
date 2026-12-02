---
id: CP1-st1
tier: read-state
minutes: 10
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The fact used up too soon

`s` is a retry schedule: `s k` is the wait, in seconds, before retry `k`. The hypothesis `h` says
the schedule outgrows every deadline: whatever deadline `d` you name, some retry waits longer
than `d`. The claim: for every timeout `t`, some retry `j` waits longer than `t`, and some retry
`k` waits longer than retry `j` does. The claim is true. A teammate's attempt runs four tactic
lines without an error and then has nothing left to try.

Read the attempt, `attempt/TwoLongerWaits.lean`, one step at a time:

```sh
./prove goals checkpoints/CP1-after-07/states/1-the-fact-used-up-too-soon/attempt/TwoLongerWaits.lean
```

That prints the list of steps with their line numbers. To see the hypotheses and the goal before
and after one step, add `:` and its line number to the file name. In the editor, put the cursor
at the end of each tactic line in turn instead. For each step, ask: can you name a schedule `s`, a
timeout `t` and a retry `j` for which every hypothesis after the step is true and the goal is
false? If you can, no tactic can prove the goal from that context.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `unprovable_at`: the line number of the tactic after which no tactic could finish the
     proof, as the editor and `./prove goals` number the lines (digits only).
   - `second_use`: a finished proof uses `h` twice, first at `t`. Write the second value as a
     Lean term, in the names of the attempt.
   - `exists_after`: the line number of the tactic in the attempt after which that second value
     first exists (digits only).
2. Prove `two_longer_waits` in `WaitsFix.lean`. The statement is locked; the moves are yours. The
   tactic policy is the CP1 policy: the tactics of chapters 00 to 07, as at lesson 07-05.

No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work.** Check this task on its own with
`./prove check checkpoints/CP1-after-07/states/1-the-fact-used-up-too-soon` (or
`./prove check CP1-st1`). It grades `WaitsFix.lean` (no `sorry`, the standard axioms, the
statement unchanged and the tactics within the CP1 policy) and compares `ANSWERS.toml` with the
protected answers; a wrong answer names the lesson to revisit. After a pass,
`solutions/checkpoints/CP1-after-07/states/1-the-fact-used-up-too-soon/EXPLAIN.md` explains each
answer.

Done when: the checkpoint check (`./prove check --checkpoint 1`, or the one-task command above)
prints "goal met" for this task's two files, `WaitsFix.lean` and `ANSWERS.toml`.
