---
id: 40-00-st
tier: read-state
minutes: 8
lesson: 40-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What the pair holds

`PairHolds.lean` holds the residue map of lesson 40-00 and a proof a teammate started: a residue plus one is at most the divisor. The first line is `obtain ⟨k, hk⟩ := d` (anchor `o1`), and then the teammate stopped. Read the state after that line: in your editor, put the cursor at the end of the line that ends `-- @at o1`, or run

```sh
./prove goals chapters/40-dependent-types/exercises/00-st-what-the-pair-holds/PairHolds.lean@o1
```

Before you look, predict each answer from lesson 40-00. Then write in `ANSWERS.toml`, between the quotes, exactly as Lean prints it (the angle brackets are typed `\<` and `\>`):

1. `gone_o1`: one hypothesis from before `o1` is gone. Its name.
2. `proof_name_o1`: the name of the hypothesis that says the divisor is positive.
3. `proof_type_o1`: the type of that hypothesis.
4. `divisor_in_goal_o1`: before `o1` the goal ended with `d.val`. What stands in that place after `o1`?

Then finish the proof in the GAP. The goal means something simpler by computation; say what with `show`, then use the proof that the pair held.

Files: `chapters/40-dependent-types/exercises/00-st-what-the-pair-holds/PairHolds.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 40-00-st` prints "goal met: pass".
