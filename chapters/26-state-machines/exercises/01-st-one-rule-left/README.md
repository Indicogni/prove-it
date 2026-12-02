---
id: 26-01-st
tier: read-state
minutes: 6
lesson: 26-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One rule left

A teammate wrote two proofs about the lease handoff in `OneRuleLeft.lean`. Each starts with `cases ha` on a step, and each `cases` line carries an anchor, `c1` or `c2`. Read the state after each one: in your editor, put the cursor at the end of the `cases ha` line, or run

```sh
./prove goals chapters/26-state-machines/exercises/01-st-one-rule-left/OneRuleLeft.lean:<line>
```

with `<line>` the line number of the `cases ha -- @at c1` line (then of the `cases ha -- @at c2` line), which the editor shows beside the line. The command prints the goals before and after that line.

Before you look, predict each answer from the rules: which rules can conclude `Step s Act.release t`, and which can conclude a step from the state where the grant was lost? Then write in `ANSWERS.toml`, between the quotes:

1. `goals_c1`: the number of goals after `cases ha` in `release_frees_leader` (anchor `c1`).
2. `guard_c1`: the type of the hypothesis that `cases` added at `c1` (its name has a dagger, `h✝`; write only the type). Copy it as the Infoview prints it, spaces included.
3. `kept_c1`: after `c1`, which of the two states, `s` or `t`, is still in the context? Write one letter.
4. `goals_c2`: the number of goals after `cases ha` in `lost_is_stuck` (anchor `c2`). Write `0` if there are none.

Then prove `release_returns_copy`: a release puts the copy of the lease back at the server. Ask which rule built `ha`, and read what the goal says about the new state.

Files: `chapters/26-state-machines/exercises/01-st-one-rule-left/OneRuleLeft.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 26-01-st` prints "goal met: pass".
