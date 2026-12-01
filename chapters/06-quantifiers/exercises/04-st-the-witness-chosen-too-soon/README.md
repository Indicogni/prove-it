---
id: 06-04-st
tier: read-state
minutes: 8
lesson: 06-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The witness chosen too soon

Some user is an owner, and every owner can edit, so some user can edit. The demo `chapters/06-quantifiers/demos/WitnessBeforeBox.lean` tries to prove this, chooses a user too early, and stops at `sorry`.

Read its step list, either with the cursor on each line in the editor or with:

```sh
./prove goals chapters/06-quantifiers/demos/WitnessBeforeBox.lean
```

Then:

1. In `chapters/06-quantifiers/NOTES.md` (written by `./prove notes 06`), under 06-04, write the step after which no tactic could finish the proof, and why: what does the goal ask about, and what does the opened box tell you about?
2. Prove `someone_can_edit` in the starter `chapters/06-quantifiers/exercises/04-st-the-witness-chosen-too-soon/SomeoneCanEdit.lean`. There is no `guest` here to choose.

Done when: `./prove check 06-04-st` prints "goal met: pass".
