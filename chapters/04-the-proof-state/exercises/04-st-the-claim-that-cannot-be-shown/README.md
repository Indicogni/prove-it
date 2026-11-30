---
id: 04-04-st
tier: read-state
minutes: 6
lesson: 04-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The claim that cannot be shown

The payout release has a second way to make the parts add up: `auditRule : auditPassed → sumsMatch`, an audit that passed gives a payout and a fee that add up to the money held. The cap holds (`hCap : feeCapped`), and the three payout rules are in the context. Nothing says an audit passed. A teammate's proof that the release may go ahead gets stuck.

Read the teammate's attempt, `chapters/04-the-proof-state/demos/SufficesAuditDeadEnd.lean`. Step through it in the editor (put the cursor at the end of each tactic line), or print every step and its goals with:

```sh
./prove goals chapters/04-the-proof-state/demos/SufficesAuditDeadEnd.lean
```

Add `:<line>` to the file name, with the number of the line you want, to print the state before and after the tactic on that line.

1. In `chapters/04-the-proof-state/NOTES.md` (written by `./prove notes 04`), under 04-04, write the step after which the goal became unprovable, and why: give a choice of true and false for the atoms that makes every hypothesis true and the stuck goal false (lesson 04-03). Check your note against the 04-04-st hints in `HINTS.md`; the grader checks only the proof.
2. Prove the same statement, `release_ok`, in the starter: fill the one GAP, through the fee facts. A correct proof does not use `auditRule`, so the editor shows an unused-variable warning on it: that warning is expected here, because `auditRule` is the tempting route this item is about.

Repo path: `chapters/04-the-proof-state/exercises/04-st-the-claim-that-cannot-be-shown/ClaimCannotBeShown.lean`

Done when: `./prove check 04-04-st` prints "goal met: pass".
