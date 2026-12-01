---
id: 06-03-st
tier: read-state
minutes: 6
lesson: 06-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The wrong user first

Some user cannot edit (`h : ∃ u, ¬ canEdit u`), so not every user can edit. A teammate wrote the proof with one more user in scope, `admin`, used the "every user" assumption at `admin` before opening the box, and got stuck.

Read their attempt, `chapters/06-quantifiers/demos/NotEveryoneEdits.lean`, step by step. Run `./prove goals chapters/06-quantifiers/demos/NotEveryoneEdits.lean`, or put the cursor on each line in the editor and watch the Infoview.

1. In `chapters/06-quantifiers/NOTES.md` (written by `./prove notes 06`), under 06-03, write the step after which no tactic could finish the proof, and why. Say what `hall` says after that step, and which user `hu` is about.
2. Prove the statement in `chapters/06-quantifiers/exercises/03-st-the-wrong-user-first/LockedOut.lean`. There is no `admin` here, so every hypothesis is needed.

Done when: `./prove check 06-03-st` prints "goal met: pass".
