---
id: 33-04-st
tier: read-state
minutes: 6
lesson: 33-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The missing bound

A teammate wants to show that every cube leaves remainder 0, 1 or 8 on division by 9. They recorded how the remainder of `n ^ 3` depends on the remainder of `n`, named that remainder `r` with `set`, and asked `interval_cases r` for one case per value. Lean stopped them. Their attempt is `math/chapters/33-number-theory/demos/MissingBoundAttempt.lean`. Read its states: in your editor, put the cursor at the end of each line that ends `-- @at …` and watch the Infoview, or run

```sh
./prove goals math/chapters/33-number-theory/demos/MissingBoundAttempt.lean
```

Add `:<line>` to the file name, with the number of the line you want, to print the state before and after the tactic on that line.

Before you look, predict each answer from lesson 33-04. Then write in `ANSWERS.toml`, between the quotes:

1. `failing_anchor`: the anchor of the line Lean rejects (`m1`, `m2` or `m3`).
2. `missing_bound`: `interval_cases` needs a lower and an upper bound on `r`. Which one does it not find: `lower` or `upper`?
3. `bound_lemma`: the name of the library lemma that supplies the missing bound.

Then open `CubesModNine.lean`. The teammate's first two lines are supplied. Finish the proof inside the GAP. `exact?`, `apply?`, `hint` and `aesop` are turned off here.

Files: `math/chapters/33-number-theory/exercises/04-st-the-missing-bound/CubesModNine.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 33-04-st` prints "goal met: pass".
