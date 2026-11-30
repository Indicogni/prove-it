---
id: 04-06-st
tier: read-state
minutes: 6
lesson: 04-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where Lean noticed

A teammate proves that a member with a verified address, who is signed in, may comment and is signed in. The proof is a pair: its first half is a tactic block inside the term, and that block stops one step short. Read the attempt, `chapters/04-the-proof-state/demos/NestedByEndsEarly.lean`. Put the cursor at the end of each line in turn, or print every step and its goals with:

```sh
./prove goals chapters/04-the-proof-state/demos/NestedByEndsEarly.lean
```

1. In `chapters/04-the-proof-state/NOTES.md` (written by `./prove notes 04`), under 04-06, write the line where Lean reported the problem, the line where the missing step belongs, and why the two differ. Check your note against the 04-06-st hints in `HINTS.md`; the grader checks only the proof.
2. Finish the proof in the starter. The teammate's lines are supplied; fill the one GAP, at the end of the tactic block, with the missing step.

The file ends with a witness, as in 04-01-ex1: the theorem applied to concrete truth values, which `./prove check` proves once your proof is done.

Repo path: `chapters/04-the-proof-state/exercises/06-st-where-lean-noticed/WhereLeanNoticed.lean`

Done when: `./prove check 04-06-st` prints "goal met: pass".
