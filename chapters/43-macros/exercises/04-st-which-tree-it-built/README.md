---
id: 43-04-st
tier: read-state
minutes: 6
lesson: 43-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which tree it built

`chapters/43-macros/examples/FormulaTrees.lean` states three equalities with the formula language of lesson 43-04. Each proof starts with `simp only [Formula.eval]`, which carries an anchor (`t1`, `t2`, `t3`). Before that step, the goal shows the `Formula` value that each `[prop| …]` became: the tree the parser built, written out with constructors. Read those states:

```sh
./prove goals chapters/43-macros/examples/FormulaTrees.lean --anchors
```

Or open the file in the editor and put the cursor at the start of each anchored line in turn.

1. Before you look, predict each tree from the levels in the file. Then, in `ANSWERS.toml` beside this README, answer the four questions between the quotes, copying from the goals exactly as Lean prints them. The last question is about `chapters/43-macros/demos/DslPrecedence.lean`, the file of the lesson's error.
2. In `TreeReadings.lean`, prove `readings_differ`: the two readings of `0 ∨ 1 ∧ 2` have different truth values when only atom 0 is true. The statement uses no language, only constructors; it is closed, so evaluating it decides it.

File: `chapters/43-macros/exercises/04-st-which-tree-it-built/TreeReadings.lean`, with `ANSWERS.toml` beside it.

Done when: `./prove check 43-04-st` prints "goal met: pass".
