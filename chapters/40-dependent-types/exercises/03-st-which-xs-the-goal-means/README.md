---
id: 40-03-st
tier: read-state
minutes: 8
lesson: 40-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which `xs` the goal means

`MergedLength.lean` holds a merged batch `xs : Vec α (n + m)` with `h : 0 < n + m`, and a proof a teammate started: its list has a length of the form "something plus one". The first line is `generalize hk : n + m = k at xs` (anchor `r1`), then `cases xs with`, and the teammate stopped. Read the states: in your editor, put the cursor at the end of the line that ends `-- @at r1`, and then on the `sorry` of the `nil` case; or run

```sh
./prove goals chapters/40-dependent-types/exercises/03-st-which-xs-the-goal-means/MergedLength.lean:LINE
```

with `LINE` replaced by the number of that line.

Before you look, predict each answer from lesson 40-03. Then write in `ANSWERS.toml`, between the quotes:

1. `vectors_r1`: after r1, how many vectors are in the context (hypotheses whose type starts with `Vec`)? In lesson 40-03, `rw [h] at xs` left two.
2. `xs_type_r1`: the type of `xs` after r1, exactly as Lean prints it.
3. `untouched_r1`: after r1, one hypothesis other than `hk` still mentions `n + m`. Its name.
4. `hk_nil`: in the `nil` case, what `hk` says, exactly as Lean prints it.

Then finish both cases in the GAPs. In the `nil` case, look at the goal itself before you write anything: is it true on its own?

Files: `chapters/40-dependent-types/exercises/03-st-which-xs-the-goal-means/MergedLength.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 40-03-st` prints "goal met: pass".
