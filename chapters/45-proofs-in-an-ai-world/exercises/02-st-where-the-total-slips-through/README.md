---
id: 45-02-st
tier: read-state
minutes: 6
lesson: 45-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the total slips through

`chapters/45-proofs-in-an-ai-world/demos/SumMeetsContract.lean` proves the contract's `le_best`, "every score is at most the top score", twice: as `le_bestSum` for the agent's top score, which is the total of the board, and as `le_bestMax` for the largest score. Both proofs build. The file then proves, for the total, three clauses the contract does not have, the distractors of lesson 45-02's commit b. Read the proof states to see what each proof needed: each step that unfolds `total` turns the total into a sum. Open the file and put the cursor at the end of a line marked `-- @at`, or run

```sh
./prove goals chapters/45-proofs-in-an-ai-world/demos/SumMeetsContract.lean --anchors
```

Answer three questions in `ANSWERS.toml`, next to this README. Each answer is a target or a condition as the Infoview shows it, without the `⊢`.

- `append_step`: in `bestSum_le_append`, the target right after the step at `a1`.
- `zeros_step`: in `bestSum_zeros`, the target right after the step at `z1`.
- `max_condition`: in `le_bestMax`, the condition of the `if` in the target right before the step at `m2`.

Then, in `TotalAboveMax.lean`, prove `bestMax_le_bestSum`: the largest score is at most the total, on every board. It is the reason `le_best` alone cannot tell the two apart.

Repo path: `chapters/45-proofs-in-an-ai-world/exercises/02-st-where-the-total-slips-through/`

Done when: `./prove check 45-02-st` prints "goal met: pass".
