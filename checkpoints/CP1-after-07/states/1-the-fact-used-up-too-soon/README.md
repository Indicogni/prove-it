---
id: CP1-states-1
tier: read-state
minutes: 8
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The fact used up too soon

`s` is a retry schedule: `s k` is the wait, in seconds, before retry `k`. The hypothesis `h` says
the schedule outgrows every deadline: whatever deadline `d` you name, some retry waits longer
than `d`. The claim: for every timeout `t`, some retry `j` waits longer than `t`, and some retry
`k` waits longer than retry `j` does. The claim is true. A teammate's attempt runs four tactic
lines without an error and then has nothing left to try.

Read the attempt, `TwoLongerWaits.lean` in this folder. Step through it in the editor (put the
cursor at the end of each tactic line), or print the goals before and after the tactic on one
line of the file:

```sh
./prove goals checkpoints/CP1-after-07/states/1-the-fact-used-up-too-soon/TwoLongerWaits.lean:<line>
```

Run it once for each tactic line, with that line's number in place of `<line>`.

Answer in your own notes, before you look anything up:

1. After which step could no tactic finish the proof? Name the step by its text.
2. Why? A good answer names a schedule `s`, a timeout `t` and a retry `j` for which every
   hypothesis in the context after the last step is true and the goal is still false. If such
   values exist, no tactic can prove the goal from that context.
3. A finished proof uses `h` twice. At which two values, and after which step does the second
   value first exist?

Write your answers before you compare them with
`solutions/checkpoints/CP1-after-07/states/ANSWERS.md`.
