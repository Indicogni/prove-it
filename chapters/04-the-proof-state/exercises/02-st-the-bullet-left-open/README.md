---
id: 04-02-st
tier: read-state
minutes: 6
lesson: 04-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The bullet left open

A teammate proved that a user who is signed in, verified and a member of the workspace passes all three checks of the share service, `signedIn ∧ verified ∧ member`. Lean rejected the proof with one error.

Read the teammate's attempt, `chapters/04-the-proof-state/demos/BulletLeftOpen.lean`. Check it, then print every step and the goals after it:

```sh
./prove check chapters/04-the-proof-state/demos/BulletLeftOpen.lean
./prove goals chapters/04-the-proof-state/demos/BulletLeftOpen.lean
```

You can also step through it in the editor: put the cursor at the end of each tactic line.

1. In `chapters/04-the-proof-state/NOTES.md` (written by `./prove notes 04`), under 04-02, write which goal was left open, which line Lean reported it at, and why there and not at the last line of the file.
2. Prove the same statement, `all_three_checks`, in the starter. Both `constructor` lines and the bullets are supplied, with the nested bullet the teammate forgot; fill the two GAPs, one per goal of the inner split. Before you write, put the cursor in each GAP and read which goal it holds.

Repo path: `chapters/04-the-proof-state/exercises/02-st-the-bullet-left-open/AllThreeChecks.lean`

Done when: `./prove check 04-02-st` prints "goal met: pass".
