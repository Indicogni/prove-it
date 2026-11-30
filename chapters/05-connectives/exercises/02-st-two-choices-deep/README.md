---
id: 05-02-st
tier: read-state
minutes: 8
lesson: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two choices deep

An integer is negative, zero or positive. The demo `chapters/05-connectives/demos/NestedDeadEnd.lean` proves that the same three cases hold in the opposite order, and goes wrong in one case. `a ∨ b ∨ c` means `a ∨ (b ∨ c)`, so one split gives three cases, and reaching the side at the far right of the goal takes two choices.

Read its step list, either with the cursor on each line in the editor or with:

```sh
./prove goals chapters/05-connectives/demos/NestedDeadEnd.lean
```

Then:

1. In `chapters/05-connectives/NOTES.md` (written by `./prove notes 05`), under 05-02, write the step after which the goal became unprovable, and why nothing after it can recover.
2. Prove `sign_reverse` in the starter `chapters/05-connectives/exercises/02-st-two-choices-deep/SignReverse.lean`.

Done when: `./prove check 05-02-st` prints "goal met: pass".
