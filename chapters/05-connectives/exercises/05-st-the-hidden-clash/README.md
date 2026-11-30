---
id: 05-05-st
tier: read-state
minutes: 6
lesson: 05-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The hidden clash

`chapters/05-connectives/demos/HiddenClash.lean` proves that a user can delete, from four share-policy facts that never mention deletion. Read its proof state before the line `exfalso` runs:

```sh
./prove goals chapters/05-connectives/demos/HiddenClash.lean
```

In your editor, put the cursor at the start of the `exfalso` line to see the state before it, and at the end of that line to see the state after it.

1. In `chapters/05-connectives/NOTES.md` (written by `./prove notes 05`), under 05-05, write which two facts clash, through which rules, and why `exfalso` loses nothing here, while the same move in `demos/EarlyExfalso.lean` (05-03) turned a provable goal into an unprovable one.
2. Prove the statement in the starter: the four facts give `False`.

File: `chapters/05-connectives/exercises/05-st-the-hidden-clash/SuspendedUserClash.lean`

Done when: `./prove check 05-05-st` prints "goal met: pass".
