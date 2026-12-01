---
id: 09-05-st
tier: read-state
minutes: 6
lesson: 09-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The `if` left in `ih`

`demos/InsertIfLeft.lean` proves `insert_sorted` with one step left out, and Lean refuses it. Read its proof state where it fails: in your editor, open `chapters/09-recursion-and-specs/demos/InsertIfLeft.lean` and put the cursor at the start of the `exact` line marked `-- @at f2`, or run

```sh
./prove goals chapters/09-recursion-and-specs/demos/InsertIfLeft.lean:LINE
```

with `LINE` replaced by the line number of the `exact` line marked `-- @at f2`. Without `:LINE` the command prints only goal counts. Read the goal itself, as the goal display shows it, not the type that the error message says Lean expected.

Then write in `ANSWERS.toml`, between the quotes:

1. `ih_condition`: `ih` still contains an `if` there. Write its condition, as Lean prints it.
2. `goal_list`: the goal there has no `if` left. Write the list inside its `Sorted`, as Lean prints it.
3. `impossible_cases`: a correct proof splits `ih` in both cases of the goal, which makes four cases. In how many of them do two hypotheses contradict each other? Write a number.

Then prove `cons_insert_sorted` in `ConsInsert.lean`: the hard step of `insert_sorted` on its own. `x` does not go in front of `y`, and `h` says that inserting `x` into `z :: rest` gives a sorted list. Unfold `insert` in `h` and in the goal, split both, and pair the cases.

Files: `chapters/09-recursion-and-specs/exercises/05-st-the-if-left-in-ih/ConsInsert.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 09-05-st` prints "goal met: pass".
