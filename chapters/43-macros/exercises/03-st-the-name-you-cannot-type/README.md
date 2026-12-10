---
id: 43-03-st
tier: read-state
minutes: 6
lesson: 43-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The name you cannot type

`InaccessibleNames.lean` holds a teammate's proof. They wrote a tactic `intro_h` for `intro h`, used it twice (anchors `t1` and `t2`), and then tried `exact h`, which Lean refused. Read the state after each use: in your editor, put the cursor at the end of the line that ends `-- @at t1`, then `-- @at t2`, or run

```sh
./prove goals chapters/43-macros/exercises/03-st-the-name-you-cannot-type/InaccessibleNames.lean --anchors
```

Before you look, predict each answer from lesson 43-03. Then write in `ANSWERS.toml`, between the quotes, exactly as Lean prints it:

1. `name_t1`: the name Lean shows for the new hypothesis after `t1`.
2. `name_p_t2`: after `t2`, the name Lean shows for the hypothesis of type `p`.
3. `type_plain_t2`: after `t2`, the type of the hypothesis whose name has no raised number.
4. `exact_h_t2`: at `t2`, is there a hypothesis that `exact h` can refer to? Write yes or no.

Then finish the proof in the GAP without writing the name of a hypothesis.

Files: `chapters/43-macros/exercises/03-st-the-name-you-cannot-type/InaccessibleNames.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 43-03-st` prints "goal met: pass".
