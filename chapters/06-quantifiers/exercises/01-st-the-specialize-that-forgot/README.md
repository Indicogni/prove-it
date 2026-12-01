---
id: 06-01-st
tier: read-state
minutes: 6
lesson: 06-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The specialize that forgot

Every user can edit (`h : ∀ u, canEdit u`), so `alice` and `bob` can both edit. A teammate's proof starts with `specialize h alice`, splits the goal, closes the first half and gets stuck on the second.

Read the teammate's attempt, `chapters/06-quantifiers/demos/SpecializeForgets.lean`. Step through it in the editor (put the cursor at the end of each tactic line), or print every step and its goals with:

```sh
./prove goals chapters/06-quantifiers/demos/SpecializeForgets.lean
```

1. In `chapters/06-quantifiers/NOTES.md` (written by `./prove notes 06`), under 06-01, write the step after which no tactic could finish the proof, and why.
2. Prove the same statement, `both_can_edit`, in the starter: fill the one GAP. `specialize` is turned off for this item, so that `h` stays general.

Repo path: `chapters/06-quantifiers/exercises/01-st-the-specialize-that-forgot/BothCanEdit.lean`

Done when: `./prove check 06-01-st` prints "goal met: pass".
