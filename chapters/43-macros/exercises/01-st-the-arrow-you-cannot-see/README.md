---
id: 43-01-st
tier: read-state
minutes: 6
lesson: 43-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The arrow you cannot see

`HiddenArrow.lean` holds a proof a teammate started: on `Nat`, for a positive `n`, `n - 1 ≠ n`. They wrote `intro n` (anchor `i1`) and `intro hn` (anchor `i2`), saw a goal with no arrow in it, and stopped, sure that nothing was left to introduce. Read the state after each line: in your editor, put the cursor at the end of the line that ends `-- @at i1`, then `-- @at i2`, or run

```sh
./prove goals chapters/43-macros/exercises/01-st-the-arrow-you-cannot-see/HiddenArrow.lean --anchors
```

Before you look, predict each answer from lesson 43-01. Then write in `ANSWERS.toml`, between the quotes, exactly as Lean prints it:

1. `goal_i1`: the goal after `intro n`, without the `⊢`.
2. `hn_type_i2`: the type of `hn` after `intro hn`.
3. `intros_left_i2`: after `i2` the goal shows no arrow. How many more `intro` steps can you take before the goal is `False`? A number.
4. `hiding_symbol_i2`: the symbol in the goal at `i2` that hides that arrow.

Then finish the proof in the GAP: introduce what is left, and close the goal with `omega`.

Files: `chapters/43-macros/exercises/01-st-the-arrow-you-cannot-see/HiddenArrow.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 43-01-st` prints "goal met: pass".
