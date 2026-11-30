---
id: 04-05-st
tier: read-state
minutes: 6
lesson: 04-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The error inside the term

A teammate proved "the user may view and may comment" as a mixed proof: a pair whose first half is a term and whose second half is a tactic block. Lean rejects it.

Read the teammate's attempt, `chapters/04-the-proof-state/demos/TermWithBadBlock.lean`. Put the cursor at the end of each line of its tactic block and read the goal there, or print every step with:

```sh
./prove goals chapters/04-the-proof-state/demos/TermWithBadBlock.lean
```

1. In `chapters/04-the-proof-state/NOTES.md` (written by `./prove notes 04`), under 04-05, write which part of the proof holds the error (the term half or the tactic block, and which line), which goal was open at that line, and why the line does not fit it.
2. Prove the same statement, `view_and_comment`, in the starter: fill the one GAP. A term, a script or a mix all pass; `trivial` is turned off for this item.

Repo path: `chapters/04-the-proof-state/exercises/05-st-the-error-inside-the-term/ErrorInsideTerm.lean`

Done when: `./prove check 04-05-st` prints "goal met: pass".
