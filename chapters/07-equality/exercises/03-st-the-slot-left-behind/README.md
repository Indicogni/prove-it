---
id: 07-03-st
tier: read-state
minutes: 6
lesson: 07-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The slot left behind

A queue's buffer has 32 places, and a configuration check proved `h : 32 = size`. A teammate wants every slot's index to be below 32. Their proof rewrites the slot, then hands over the slot's own range proof, and Lean refuses the last line. Read the attempt, `chapters/07-equality/demos/SlotLeftBehindAttempt.lean`:

```sh
./prove goals chapters/07-equality/demos/SlotLeftBehindAttempt.lean:18
```

Or open it in the editor and put the cursor at the end of each tactic line in turn.

1. In `ANSWERS.toml`, next to this README, answer the two questions: the tactic line after which the goal talks about a slot you cannot name, and whether the goal then mentions the old slot or the new one. Copy the tactic without the trailing comment that starts with `--`, and write it as Lean prints it: the arrow as `←`, not `<-`.
2. Prove `index_lt_32` in `SlotLeftBehind.lean` without rewriting the slot. Mind the direction of `h`. The item asks for `rw`.

The file ends with a witness: the theorem applied to a 32-place buffer and its last slot, which `./prove check` proves once your proof is done.

Repo path: `chapters/07-equality/exercises/03-st-the-slot-left-behind/`

Done when: `./prove check 07-03-st` prints "goal met: pass".
