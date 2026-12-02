---
id: 30-01-st
tier: read-state
minutes: 6
lesson: 30-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The witness that fails

A teammate wants to show that some natural number lies strictly between 3 and 10. They wrote `use` with a witness, then `decide`, and Lean rejected the last line. They concluded that `decide` cannot handle this goal. Read their attempt:

```sh
./prove goals math/chapters/30-meeting-mathlib/demos/WrongWitness.lean
```

Or open `math/chapters/30-meeting-mathlib/demos/WrongWitness.lean` and put the cursor at the end of each line that ends `-- @at …`.

1. In `math/chapters/30-meeting-mathlib/NOTES.md` (written by `./prove notes 30`), under 30-01, copy the goal that is left after the `use` line, as the Infoview shows it. Then name the step that made the goal unprovable, say why that step is a CHOICE and not a SAFE move, and say whether the teammate's conclusion about `decide` is right.
2. In `BetweenThreeAndTen.lean`, prove the statement. The check requires `use`.

The file is `math/chapters/30-meeting-mathlib/exercises/01-st-the-witness-that-fails/BetweenThreeAndTen.lean`.

Done when: `./prove check 30-01-st` prints "goal met: pass".
