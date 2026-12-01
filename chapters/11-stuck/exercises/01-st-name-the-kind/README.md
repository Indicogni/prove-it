---
id: 11-01-st
tier: read-state
minutes: 6
lesson: 11-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Name the kind

`chapters/11-stuck/demos/KindsToName.lean` holds four proof attempts, and each stops at an `omega` that cannot close its goal: joined lists, a tiled floor, a switch, and half of a number. Read the proof state before each failed step: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/11-stuck/demos/KindsToName.lean
```

For each attempt, ask the questions of figure I58 in order. Is the theorem false? Try small inputs, with `#eval` or by hand; do not trust the look of `omega`'s message. If it is false, does the code do what its comment says? If it is true, does what the proof carries admit a bad state?

Then write one letter in each table of `ANSWERS.toml`, in this folder: `a` (a bug in the code), `b` (a false statement), `c` (what the proof carries, an induction hypothesis or invariant, is too weak) or `d` (a missing lemma). Write the letter alone, without brackets.

File: `chapters/11-stuck/exercises/01-st-name-the-kind/ANSWERS.toml`

Done when: `./prove check 11-01-st` prints "goal met".
