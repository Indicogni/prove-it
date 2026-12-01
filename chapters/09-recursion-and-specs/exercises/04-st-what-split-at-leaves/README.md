---
id: 09-04-st
tier: read-state
minutes: 6
lesson: 09-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What `split at` leaves

`SplitAtStates.lean` proves `collatzFuel_done_lt`: an answer `Outcome.done k` of the budgeted Collatz count always used fewer than `fuel` steps. Every step carries an anchor, `r1` to `r11`. Read the state after the anchored lines: in your editor, put the cursor at the end of the line, or run

```sh
./prove goals chapters/09-recursion-and-specs/exercises/04-st-what-split-at-leaves/SplitAtStates.lean:LINE
```

with `LINE` replaced by the line number of the anchor you are reading (the line that ends `-- @at r4`, for example). Without `:LINE` the command prints only how many goals each step leaves, not the goals themselves.

Before you look, predict each answer from the definition of `collatzFuel`. Then write in `ANSWERS.toml`, between the quotes:

1. `second_case_r4`: after `split at h` at `r4` there are two goals. Write the case name of the second one, as Lean prints it after `case`.
2. `added_r4`: in that second goal, `split at h` added a hypothesis named `h✝`. Write its type.
3. `call_result_r7`: after `split at h` at `r7`, the second goal has a hypothesis `heq✝` about the recursive call. Write the value it says the call returned.
4. `goals_r11`: how many goals does `cases h` at `r11` leave? Write a number, `0` if there are none.

Then prove `collatzFuel_done_zero`: when the count answers `Outcome.done 0`, the start was already at most 1. You need no induction. Split the fuel into its two shapes with `cases fuel` (one `next` per shape), then take `h` apart as the anchored proof does. Ask in each case: can `h` still hold?

Files: `chapters/09-recursion-and-specs/exercises/04-st-what-split-at-leaves/SplitAtStates.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 09-04-st` prints "goal met: pass".
