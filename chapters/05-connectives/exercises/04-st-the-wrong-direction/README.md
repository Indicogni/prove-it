---
id: 05-04-st
tier: read-state
minutes: 6
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The wrong direction

`chapters/05-connectives/demos/WrongDirection.lean` tries to show that an owner can edit, from the edit policy `hPolicy : canEdit ↔ owner ∨ editor`. It builds `hRole : owner ∨ editor` and then takes a direction out of `hPolicy`. Lean refuses.

Read the file and its error. In the editor, put the cursor on each line of the proof in turn; in the terminal, run:

```sh
./prove goals chapters/05-connectives/demos/WrongDirection.lean
./prove check chapters/05-connectives/demos/WrongDirection.lean
```

1. In `chapters/05-connectives/NOTES.md` (written by `./prove notes 05`), under 05-04, write the line Lean blames, the term it underlines, what that term has and what Lean expected there, and why: which way does the direction the demo took out of `hPolicy` go?
2. Prove the statement in the starter, `edit_of_owner`, with the direction that ends in `canEdit`.

File: `chapters/05-connectives/exercises/04-st-the-wrong-direction/EditOfOwner.lean`. Edit only the GAP region.

Done when: `./prove check 05-04-st` prints "goal met: pass".
