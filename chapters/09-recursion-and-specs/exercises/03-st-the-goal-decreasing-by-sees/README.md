---
id: 09-03-st
tier: read-state
minutes: 6
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The goal decreasing_by sees

`demos/EuclidMeasure.lean` defines Euclid's algorithm twice. The first copy, `euclidMeasureOnly`, names its measure with `termination_by b` and gives no `decreasing_by`. Lean refuses it, and the message, with the goal Lean could not prove, is pinned in the comment above the definition. Open `chapters/09-recursion-and-specs/demos/EuclidMeasure.lean` and read that comment. (To see the message live, delete the line `#guard_msgs in` above `euclidMeasureOnly` in your editor and put the cursor on the definition; restore the line afterwards.)

`SwappedEuclid.lean`, next to this README, defines `gcdMod`: Euclid's algorithm with the divisor on the left. Its measure is `a`.

1. In `ANSWERS.toml`, answer the three questions: the hypothesis Lean supplied in the goal for `euclidMeasureOnly`, the branch of the `if` that gives it, and the goal Lean must prove for `gcdMod`'s recursive call.
2. Prove `mod_shrinks` in `SwappedEuclid.lean` (GAP g1). `gcdMod`'s `decreasing_by` applies it.

Repo path: `chapters/09-recursion-and-specs/exercises/03-st-the-goal-decreasing-by-sees/`

Done when: `./prove check 09-03-st` prints "goal met: pass".
