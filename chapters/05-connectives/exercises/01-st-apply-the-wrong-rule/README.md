---
id: 05-01-st
tier: read-state
minutes: 6
lesson: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Apply the wrong rule

The share policy has two rules that end in `canEdit`: `editorRule : signedIn ∧ editor → canEdit` and `ownerRule : owner → canEdit`. This user is signed in and is an editor; nothing says they own the document. A teammate's proof that they may edit gets stuck.

Read the teammate's attempt, `chapters/05-connectives/demos/ApplyWrongRule.lean`. Step through it in the editor (put the cursor at the end of each tactic line), or print every step and its goal count with:

```sh
./prove goals chapters/05-connectives/demos/ApplyWrongRule.lean
```

Add `:<line>` to the file name, with the number of the line you want, to print the state before and after the tactic on that line.

1. In `chapters/05-connectives/NOTES.md` (written by `./prove notes 05`), under 05-01, write the step after which the goal became unprovable, and why.
2. Prove the same statement, `editor_can_edit`, in the starter: fill the one GAP. A correct proof does not use `ownerRule`, so the editor shows an unused-variable warning on it: that warning is expected here, because `ownerRule` is the tempting wrong rule this item is about.

Repo path: `chapters/05-connectives/exercises/01-st-apply-the-wrong-rule/EditorCanEdit.lean`

Done when: `./prove check 05-01-st` prints "goal met: pass".
