---
id: 35-04-st
tier: read-state
minutes: 6
lesson: 35-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What intro introduced

In `math/chapters/35-limits/demos/TendstoUnfolds.lean`, `intro ε hε` on the goal `Tendsto a atTop (nhds L)` introduced a set and a membership, as the lesson showed. `math/chapters/35-limits/examples/Bridge.lean` writes `intro h ε hε` in its first direction (anchor `b3`), with Mathlib's definition on the right of the goal. Read the state that line leaves. Open the file in your editor and put the cursor at the end of the line with `-- @at b3`, or print the state before and after that line in the terminal:

```sh
./prove goals math/chapters/35-limits/examples/Bridge.lean@b3
```

Then answer three questions in `ANSWERS.toml`, next to this README, between the quotes. Copy from the state as Lean prints it.

1. `case_tag`: the goal after the `intro` carries a case tag, on the line that starts with `case`. Write the word after `case`.
2. `h_type`: the type of `h` after the `intro`.
3. `heps_type`: the type of `hε` after the `intro`.

The file is `math/chapters/35-limits/exercises/04-st-what-intro-introduced/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 35-04-st` prints "goal met".
