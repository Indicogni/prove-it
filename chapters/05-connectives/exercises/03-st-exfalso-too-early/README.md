---
id: 05-03-st
tier: read-state
minutes: 6
lesson: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Exfalso too early

A user is an owner or an editor (`h : owner ∨ editor`), and their ownership was revoked (`hRevoked : ¬owner`). So they are an editor. A teammate started the proof with `exfalso` and got stuck in one case.

Read their attempt, `chapters/05-connectives/demos/EarlyExfalso.lean`, step by step. Run `./prove goals chapters/05-connectives/demos/EarlyExfalso.lean`, or put the cursor on each line in the editor and watch the Infoview.

1. In `chapters/05-connectives/NOTES.md` (written by `./prove notes 05`), under 05-03, write the step after which the goal became unprovable, and why. Say which case is stuck and what that case's context lacks.
2. Prove the statement in `chapters/05-connectives/exercises/03-st-exfalso-too-early/EditorOfRevoked.lean`.

Done when: `./prove check 05-03-st` prints "goal met: pass".
