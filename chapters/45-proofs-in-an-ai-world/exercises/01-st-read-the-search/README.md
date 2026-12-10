---
id: 45-01-st
tier: read-state
minutes: 6
lesson: 45-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the search

Two pieces of feedback a prover gets from Lean: the goal after a step that made progress, and the report of a step that failed. Read both, then turn one of them into a proof.

First look at the states of the worked file and at the report of `grind` alone:

```sh
./prove goals chapters/45-proofs-in-an-ai-world/examples/SearchGoal.lean --anchors
./prove check chapters/45-proofs-in-an-ai-world/demos/GrindAlone.lean
```

Or open each file in the editor and put the cursor on the anchored lines.

1. In `ANSWERS.toml`, next to this README, answer the four questions: the goal after anchor `s2`, the two values that `grind` assigns, and the least total a board can have when the score 1 is on it, which you work out yourself and compare with `grind`'s values.
2. In `SearchRead.lean`, prove `total_pos_of_mem`: a board that holds a positive score has a positive total. `le_total` is supplied above it, proved by induction, and locked. This is the fact `grind` was missing.

Repo path: `chapters/45-proofs-in-an-ai-world/exercises/01-st-read-the-search/`

Done when: `./prove check 45-01-st` prints "goal met: pass".
