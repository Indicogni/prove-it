---
id: 41-02-st
tier: read-state
minutes: 8
lesson: 41-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Match the premises

`MatchPremises.lean` holds a proof a teammate started: mirroring a tree keeps its size. The first line is plain `induction t` (anchor `r1`); then `case leaf =>` and `case node l r ihl ihr =>` name the two goals, and the teammate stopped. Read the states: in your editor, put the cursor at the end of the line that ends `-- @at r1`; or run

```sh
./prove goals chapters/41-under-the-hood/exercises/02-st-match-the-premises/MatchPremises.lean@r1
```

Lesson 41-02 read the recursor `Tree.rec`: one minor premise per constructor, and the node premise receives the recursor's results for both subtrees. Before you look, predict each answer from it. Then write in `ANSWERS.toml`, between the quotes:

1. `premise_first`: after r1, the first goal stands for one minor premise of `Tree.rec`. The name of its constructor.
2. `premise_with_ih`: after r1, one goal has induction hypotheses. The name of the constructor whose minor premise it stands for.
3. `result_for_r`: in `case node l r ihl ihr`, the name that holds the recursor's result for the right subtree `r`.
4. `dagger_one`: after r1, before `case` gives names, Lean prints a hypothesis `a_ih✝¹`. The name `case node l r ihl ihr` gives it. Look at which tree its type is about.

Then finish both cases in the GAPs.

Files: `chapters/41-under-the-hood/exercises/02-st-match-the-premises/MatchPremises.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 41-02-st` prints "goal met: pass".
