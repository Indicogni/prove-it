---
id: 09-02-st
tier: read-state
minutes: 6
lesson: 09-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One element at a time

The file `MemPeel.lean` has a supplied proof, `mem_12`, that uses a hypothesis `h : x ∈ [1, 2]` through `List.mem_cons`. Three of its lines carry an anchor, `c1`, `c2` and `c3`. Read the state after each one: in your editor, put the cursor at the end of the line, or run

```sh
./prove goals chapters/09-recursion-and-specs/exercises/02-st-one-element-at-a-time/MemPeel.lean:LINE
```

with `LINE` replaced by the line number of the anchor you are reading (the line that ends `-- @at c1`, for example). Without `:LINE` the command prints only how many goals each step leaves, not the goals themselves.

Before you look, predict each answer from the card of `List.mem_cons`: `a ∈ b :: l` holds exactly when `a = b` or `a ∈ l`. Then write in `ANSWERS.toml`, between the quotes:

1. `goals_c1`: the number of goals after the `rcases` line with anchor `c1`.
2. `hyp_c1`: the type of `h2` in the second of those goals, as Lean prints it after the colon.
3. `hyp_c2`: the type of `h4` after the `rcases` line with anchor `c2`.
4. `goals_c3`: the number of goals after `cases h4` (anchor `c3`). Write a number, `0` if there are none.

Then prove `le_nine_of_mem`: every element of `[2, 9, 4]` is at most `9`. Take `h` apart one element at a time, as `mem_12` does, and close each comparison with `omega`.

Files: `chapters/09-recursion-and-specs/exercises/02-st-one-element-at-a-time/MemPeel.lean` and `ANSWERS.toml` beside it. The check grades both together.

Done when: `./prove check 09-02-st` prints "goal met: pass".
