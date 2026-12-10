---
id: 22-04-st
tier: read-state
minutes: 6
lesson: 22-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where sortedness is used

`SortedUse.lean` holds the lesson's binary search and a completeness theorem, `bsearch_complete`, with its proof supplied. It states the facts about `j` as separate hypotheses instead of `Findable`, so the proof does the steps of `findable_right` and `findable_left` inside its cases. The anchored lines carry `-- @at c1` to `-- @at c8`. Read the state just before the lines anchored `c8` and `c7`: in your editor, put the cursor at the start of each anchored line. You can also list every step with

```sh
./prove goals chapters/22-hoare-triples/exercises/04-st-where-sortedness-is-used/SortedUse.lean
```

and then ask for one line with `./prove goals <file>:<line>`, using the line that list prints for the step.

Before you look, predict from the lesson: in `case2`, what has the branch at `c8` learned about `j`, and which case has no window at all? Then write in `ANSWERS.toml`, between the quotes:

1. `case2_branch`: in `case2`, the second branch of the `by_cases` (the line with anchor `c8`): the type of `hjm`, as the Infoview prints it after `hjm :`.
2. `case4_goal`: in `case4`, the goal that `omega` closes at anchor `c7`, as the Infoview prints it after the turnstile.
3. `case4_contradiction`: the name of the hypothesis of `case4` that cannot hold together with `hlo` and `hhi`.

Then prove `bsearch_finds` in GAP `g1`: in a sorted array, searching the whole array for the value of any of its cells returns something. Use `bsearch_complete` with the whole array as the window. Write `_` for the target: Lean reads it off the goal.

Files: `chapters/22-hoare-triples/exercises/04-st-where-sortedness-is-used/SortedUse.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 22-04-st` prints "goal met: pass".
