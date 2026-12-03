---
id: 35-00-st
tier: read-state
minutes: 6
lesson: 35-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the definition

Two files of the chapter, to read and not to change:

- `math/chapters/35-limits/demos/ReadTheDefinition.lean` prints the chapter's definition `TendsTo` back from Lean, with `#print`.
- `math/chapters/35-limits/demos/FixedThreshold.lean` starts a proof that the reciprocal sequence tends to 0, picks the threshold 100, and stops.

Open both in your editor. In `FixedThreshold.lean`, put the cursor at the end of the `intro n hn` line (anchor `s3`) and watch the Infoview, or print the state before and after that line in the terminal:

```sh
./prove goals math/chapters/35-limits/demos/FixedThreshold.lean@s3
```

Then answer three questions in `ANSWERS.toml`, next to this README, between the quotes:

1. `chosen_first`: in `TendsTo`, which of `ε`, `N` and `n` is chosen first? Write the letter or the word, for example `n`.
2. `n_depends_on`: the threshold `N` may depend on one of `ε` and `n`. Which one?
3. `largest_failing_eps`: at the end of the `intro n hn` line, take `n` = 100. For some tolerances `ε > 0` the goal is then false. What is the largest of them? Write it as a fraction, such as `1/7`.

The file is `math/chapters/35-limits/exercises/00-st-read-the-definition/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 35-00-st` prints "goal met".
