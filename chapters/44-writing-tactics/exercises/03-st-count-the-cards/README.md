---
id: 44-03-st
tier: read-state
minutes: 6
lesson: 44-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the cards

`CountTheCards.lean` holds the tactics `hyp` and `split_and` of lesson 44-03 and a proof a teammate started: from `hp : p`, `hq : q` and `hr : r`, prove `(q ∧ r) ∧ p`. They wrote `split_and` twice (anchors `r1` and `r2`) and stopped. Read the goal list after each line: in your editor, put the cursor at the end of the line that ends `-- @at r1`, then `-- @at r2`, or run

```sh
./prove goals chapters/44-writing-tactics/exercises/03-st-count-the-cards/CountTheCards.lean --anchors
```

Before you look, predict each answer from the picture of the goal list in lesson 44-03. Then write in `ANSWERS.toml`, between the quotes, exactly as Lean prints it:

1. `goals_r1`: how many goals are open after `r1`. A number.
2. `case_r1`: the case name of the main goal after `r1`.
3. `target_r1`: the target of the main goal after `r1`, without the `⊢`.
4. `goals_r2`: how many goals are open after `r2`. A number.
5. `right_r2`: how many of those goals have the case name `right`. A number.
6. `closes_last`: the hypothesis that closes the last goal in the list after `r2`.
7. `assign_only`: in `chapters/44-writing-tactics/demos/GoalListBookkeeping.lean`, how many unsolved goals Lean reports for the proof that uses `assign_only`. A number.

Then finish the proof in the GAP: one `hyp` per open goal, each under a bullet `·`. The starter reports "unsolved goals": `sorry` closes only the first goal in the list, and the other two are still there.

Files: `chapters/44-writing-tactics/exercises/03-st-count-the-cards/CountTheCards.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 44-03-st` prints "goal met: pass".
