---
id: 40-05-st
tier: read-state
minutes: 8
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two designs, one goal

`FirstOfTwoBatches.lean` proves one fact twice: the first reading of two joined batches is the first reading of the first batch. `head_append` uses vectors, where the first batch has the type `Vec α (n + 1)`. `headOr_append` uses plain lists, with a default value `d` and a hypothesis `h` that the first list is not empty. Both proofs start with `cases xs`, at anchors `c1` and `c2`. Read the state after each: in your editor, put the cursor at the end of the line that ends `-- @at c1` (then `c2`), or run

```sh
./prove goals chapters/40-dependent-types/exercises/05-st-two-designs-one-goal/FirstOfTwoBatches.lean --anchors
```

Before you look, predict each answer from lessons 40-02 and 40-05. Then write in `ANSWERS.toml`, between the quotes:

1. `goals_c1`: how many goals are open after `cases xs` in `head_append`. A number.
2. `case_c1`: the case name of that goal (of the first one, if there are several).
3. `rest_type_c1`: the type of the vector that `cases` took out of `xs`, the one whose name carries a `✝`, exactly as Lean prints it.
4. `first_case_c2`: the case name of the first goal after `cases xs` in `headOr_append`.
5. `nil_h_c2`: in the goal named `nil`, the type of `h`, exactly as Lean prints it.

Then finish both proofs in their GAPs: one for the vector proof, one for each goal of the list proof. The list proof needs a hypothesis to rule out an empty first batch; where does the vector proof get that fact?

Files: `chapters/40-dependent-types/exercises/05-st-two-designs-one-goal/FirstOfTwoBatches.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 40-05-st` prints "goal met: pass".
